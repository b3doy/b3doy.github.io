# b3doy — Cerita & Aplikasi

**Live:** https://b3doy.github.io/

## 🚀 Quick Start

### Prerequisites
- **Hugo Extended** v0.170+ (`choco install hugo-extended` or `brew install hugo`)
- **Git** 
- **Node.js** (optional, for npm packages)
- **Pandoc** (for EPUB conversion: `choco install pandoc`)

### Local Development
```powershell
# Clone with submodule (theme)
git clone --recurse-submodules https://github.com/b3doy/b3doy.github.io.git
cd b3doy.github.io

# Or if already cloned:
git submodule update --init --recursive

# Start dev server (includes drafts)
hugo server --buildDrafts --bind 0.0.0.0 --port 1313

# Open http://localhost:1313/
```

### Create New Post
```powershell
# Blog post
hugo new content posts/my-new-post.md

# Project page
hugo new content projects/my-project.md
```

---

## 📦 Deploy to GitHub Pages (Free, Automatic)

### Push Local Repo
```powershell
cd "C:\Users\USER\Documents\paseo-ops\blog-hugo"
git remote add origin https://github.com/b3doy/b3doy.github.io.git
git branch -M main
git push -u origin main
```

### Enable GitHub Pages
1. Go to repo **Settings** → **Pages** (left sidebar)
2. **Source**: "GitHub Actions" (not "Deploy from branch")
3. Save

The `hugo.toml` base URL is already set to `https://b3doy.github.io/`. Each push to
`main` builds and deploys the site automatically.

### 5. Custom Domain (Optional)
- Add `CNAME` file to `static/` with your domain
- Configure DNS: `CNAME` → `b3doy.github.io`
- Enable "Enforce HTTPS" in Pages settings

---

## 📚 Legacy EPUB-to-post converter

Drop `.epub` files into `content/epub-input/` → auto-converts to Hugo posts.
This older utility only creates draft Markdown posts and requires its watcher
to be started. It is not the DOCX/PDF book pipeline and must not be used for
paid books: converting a paid EPUB to a full Markdown post would expose its
contents.

### Requirements
```powershell
choco install pandoc
```

### Usage
```powershell
# Watch mode (run in background)
.\scripts\epub-to-hugo.ps1 -Watch

# Convert all existing EPUBs
.\scripts\epub-to-hugo.ps1 -ConvertAll

# Convert single file
.\scripts\epub-to-hugo.ps1 -Convert "content/epub-input/my-book.epub"
```

### What Happens
1. EPUB → Markdown via pandoc
2. Images extracted to `static/images/posts/<slug>/`
3. Post created at `content/posts/<slug>.md` with front matter
4. Original EPUB moved to `content/epub-input/processed/`
5. Post is **draft: true** — review before publishing

---

## Automatic stories and app publishing

Save manuscripts in `..\naskah-siap-terbit\` and `.exe`/`.apk` files in
`..\aplikasi-siap-terbit\`, each with the matching `.yaml` metadata file.
When the Windows task **Paseo Website Publisher** is running, it converts
and publishes the ready files automatically. App binaries are public GitHub
Release assets. Stories are rendered for online reading only; EPUB files are
not published as downloads. Each story has a copyright section, generated
from its author metadata when the manuscript does not include one. Browser
selection and copy actions are disabled on story content, but this is not DRM
and cannot prevent screenshots or copying through developer tools. Paid books
remain drafts until payment and private delivery are configured.

Application download counts on the site come from the matching GitHub Release
asset and are fetched in the visitor's browser. GitHub Pages does not provide
per-page visitor totals on its own.

Story view counts are tracked and displayed using GoatCounter. To show public
counts, enable **Allow adding visitor counts on your website** in the GoatCounter
site settings. GoatCounter caches these counters for up to four hours.

The About page is editable at `content/about.md`. The book/app publisher does
not overwrite that file; commit and push changes to publish your own text.

See the parent project's `README.md` and the `README.txt` files in both
drop folders for exact metadata formats and setup instructions. The site
navigation is maintained in `config/_default/menus.toml`.

---

## 🎨 Theme: PaperMod

- Repository: https://github.com/adityatelange/hugo-PaperMod
- Features: Dark mode, Search, RSS, Multilingual, SEO, Social cards
- Config: `hugo.toml` → `[params]` section

### Custom Shortcodes
| Shortcode | Usage |
|-----------|-------|
| `cli` | Command blocks: `{{< cli prompt="$" >}}command{{< /cli >}}` |
| `spec-table` | Spec tables: `{{< spec-table headers="Param|Value" >}}...{{< /spec-table >}}` |
| `callout` | Alert boxes: `{{< callout type="tip" title="Tip" >}}Content{{< /callout >}}` |

---

## 📁 Structure
```
blog-hugo/
├── .github/workflows/hugo.yml    # GitHub Actions deploy
├── archetypes/                   # Post templates
├── assets/                       # Custom CSS/JS (if any)
├── content/
│   ├── epub-input/               # Drop EPUBs here
│   ├── epub-input/processed/     # Processed EPUBs
│   ├── posts/                    # Blog posts
│   ├── projects/                 # Project pages
│   └── about.md                  # About page
├── layouts/_shortcodes/          # Custom Hugo shortcodes
├── scripts/epub-to-hugo.ps1      # EPUB converter
├── static/                       # Static assets
│   ├── images/
│   └── files/
├── themes/PaperMod/              # Submodule
├── hugo.toml                     # Config
└── .gitignore
```

---

## 🔧 Useful Commands
```powershell
# Build production (to public/)
hugo --minify --gc

# Build including drafts
hugo --buildDrafts --minify

# Check broken links
hugo --minify && npx linkinator public/ --skip "mailto:"

# Update theme submodule
git submodule update --remote themes/PaperMod
```

---

## 📝 Content Guidelines

### Front Matter (Posts)
```yaml
---
title: "Post Title"
date: 2026-12-15T10:00:00+07:00
draft: false
categories: ["Geoteknik", "Python"]
tags: ["SPT", "soilproc", "pipeline"]
series: ["SoilProc Development"]
summary: "One-sentence summary for SEO/social cards."
cover:
  image: "images/posts/slug/cover.png"
  alt: "Cover description"
  relative: true
---
```

### Images
- Place in `static/images/posts/<slug>/`
- Reference in Markdown: `![Alt](/images/posts/slug/image.png)`
- Cover image: `cover.image: "images/posts/slug/cover.png"`

---

## 📄 License
Content: CC BY-NC-SA 4.0  
Code/Tools: MIT (separate repos)

---

*Built with Hugo + PaperMod • Deployed via GitHub Actions*