<#P>
.SYNOPSIS
    Monitor folder for .epub files and auto-convert to Hugo posts.

.DESCRIPTION
    Uses FileSystemWatcher to monitor content/epub-input/ folder.
    When .epub detected:
    1. Convert to Markdown using pandoc
    2. Extract images to static/images/posts/<slug>/
    3. Generate Hugo front matter (title from EPUB metadata or filename)
    4. Save to content/posts/<slug>.md (draft=true)
    5. Move processed .epub to content/epub-input/processed/

.REQUIREMENTS
    - pandoc (choco install pandoc)
    - PowerShell 5.1+

.USAGE
    .\scripts\epub-to-hugo.ps1 -Watch
    .\scripts\epub-to-hugo.ps1 -ConvertAll
    .\scripts\epub-to-hugo.ps1 -Convert "path\to\file.epub"

.NOTES
    Place .epub files in: content/epub-input/
    Processed files moved to: content/epub-input/processed/
    Posts created in: content/posts/
    Images extracted to: static/images/posts/<slug>/
</#P>

param(
    [switch]$Watch,
    [switch]$ConvertAll,
    [string]$Convert,
    [string]$InputFolder = "content/epub-input",
    [string]$OutputFolder = "content/posts",
    [string]$ImagesBase = "static/images/posts",
    [string]$ProcessedFolder = "content/epub-input/processed"
)

# Ensure folders exist
$folders = @($InputFolder, $OutputFolder, $ImagesBase, $ProcessedFolder)
foreach ($f in $folders) {
    if (-not (Test-Path $f)) { New-Item -ItemType Directory -Path $f -Force | Out-Null }
}

function Convert-EpubToHugo {
    param([string]$EpubPath)
    
    $fileName = [IO.Path]::GetFileNameWithoutExtension($EpubPath)
    $slug = $fileName -replace '[^a-zA-Z0-9\-_]', '-' -replace '-+', '-' -replace '^-|-$', ''
    $slug = $slug.ToLower()
    
    $postPath = Join-Path $OutputFolder "$slug.md"
    $imagesDir = Join-Path $ImagesBase $slug
    $processedPath = Join-Path $ProcessedFolder ([IO.Path]::GetFileName($EpubPath))
    
    if (Test-Path $postPath) {
        Write-Warning "Post already exists: $postPath"
        return
    }
    
    Write-Host "Converting: $fileName -> $slug.md"
    
    # Create images directory
    if (-not (Test-Path $imagesDir)) { New-Item -ItemType Directory -Path $imagesDir -Force | Out-Null }
    
    # Convert EPUB to Markdown + extract images using pandoc
    # --extract-media extracts images to specified directory
    # --wrap=preserve keeps line breaks
    # --markdown-headings=atx uses # style headings
    $pandocArgs = @(
        "$EpubPath",
        "-o", "$postPath",
        "--extract-media=$imagesDir",
        "--wrap=preserve",
        "--markdown-headings=atx",
        "--standalone",
        "--from=epub",
        "--to=markdown+auto_identifiers+implicit_figures"
    )
    
    try {
        & pandoc $pandocArgs
        Write-Host "  pandoc conversion successful"
    }
    catch {
        Write-Error "pandoc failed: $_"
        return
    }
    
    # Read generated markdown
    $content = Get-Content $postPath -Raw -Encoding UTF8
    
    # Extract title from first heading or use filename
    $titleMatch = [regex]::Match($content, '^#\s+(.+)$', 'Multiline')
    if ($titleMatch.Success) {
        $title = $titleMatch.Groups[1].Value.Trim()
        # Remove the first heading from content (will be in front matter)
        $content = $content -replace '^#\s+.+\n', ''
    }
    else {
        $title = $fileName -replace '[-_]', ' '
    }
    
    # Extract date from EPUB metadata if possible, else use today
    $date = (Get-Date).ToString("yyyy-MM-ddTHH:mm:sszzz")
    
    # Build front matter
    $frontMatter = @"
---
title: "$title"
date: $date
draft: true
categories: []
tags: []
series: []
summary: ""
cover:
  image: ""
  alt: "$title"
  relative: false
---

$content
"@
    
    # Write final post
    Set-Content -Path $postPath -Value $frontMatter -Encoding UTF8
    Write-Host "  Post created: $postPath"
    
    # Move processed EPUB
    Move-Item $EpubPath $processedPath -Force
    Write-Host "  EPUB moved to: $processedPath"
    
    # Show image count
    $imgCount = (Get-ChildItem $imagesDir -File -ErrorAction SilentlyContinue).Count
    if ($imgCount -gt 0) {
        Write-Host "  Images extracted: $imgCount files to $imagesDir"
    }
}

# Main logic
if ($Convert) {
    if (Test-Path $Convert) {
        Convert-EpubToHugo -EpubPath $Convert
    }
    else {
        Write-Error "File not found: $Convert"
    }
}
elseif ($ConvertAll) {
    $epubs = Get-ChildItem $InputFolder -Filter "*.epub" -File
    foreach ($epub in $epubs) {
        Convert-EpubToHugo -EpubPath $epub.FullName
    }
}
elseif ($Watch) {
    Write-Host "Watching $InputFolder for .epub files... (Ctrl+C to stop)"
    
    $watcher = New-Object System.IO.FileSystemWatcher
    $watcher.Path = $InputFolder
    $watcher.Filter = "*.epub"
    $watcher.IncludeSubdirectories = $false
    $watcher.EnableRaisingEvents = $true
    
    $action = {
        $path = $Event.SourceEventArgs.FullPath
        $name = $Event.SourceEventArgs.Name
        $changeType = $Event.SourceEventArgs.ChangeType
        
        if ($changeType -eq 'Created') {
            # Wait a bit for file to be fully written
            Start-Sleep -Seconds 2
            Convert-EpubToHugo -EpubPath $path
        }
    }
    
    Register-ObjectEvent -InputObject $watcher -EventName Created -Action $action -SourceIdentifier "EpubWatcher" | Out-Null
    
    try {
        while ($true) { Start-Sleep -Seconds 5 }
    }
    finally {
        Unregister-Event -SourceIdentifier "EpubWatcher"
        $watcher.Dispose()
        Write-Host "Stopped watching."
    }
}
else {
    Write-Host "Usage:"
    Write-Host "  .\epub-to-hugo.ps1 -Watch           # Watch folder for new .epub files"
    Write-Host "  .\epub-to-hugo.ps1 -ConvertAll      # Convert all existing .epub in input folder"
    Write-Host "  .\epub-to-hugo.ps1 -Convert 'file.epub'  # Convert specific file"
}