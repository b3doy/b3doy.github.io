(() => {
  const apiUrl = "https://api.github.com/repos/b3doy/b3doy.github.io/releases?per_page=100";
  const cacheKey = "ruang-sunyi-app-download-counts";
  const cacheDuration = 60 * 60 * 1000;
  const countElements = [...document.querySelectorAll("[data-app-download-count]")];
  const totalElement = document.querySelector("[data-app-download-total]");

  if (!countElements.length && !totalElement) return;

  const formatCount = (count) => new Intl.NumberFormat("id-ID").format(count);

  async function getReleases() {
    try {
      const cached = JSON.parse(sessionStorage.getItem(cacheKey) || "null");
      if (cached && Date.now() - cached.timestamp < cacheDuration) {
        return cached.releases;
      }
    } catch (error) {
      console.warn("Could not read cached app download counts.", error);
    }

    const response = await fetch(apiUrl, {
      headers: { Accept: "application/vnd.github+json" },
    });
    if (!response.ok) {
      throw new Error(`GitHub API returned ${response.status}`);
    }

    const releases = await response.json();
    try {
      sessionStorage.setItem(
        cacheKey,
        JSON.stringify({ timestamp: Date.now(), releases }),
      );
    } catch (error) {
      console.warn("Could not cache app download counts for this session.", error);
    }
    return releases;
  }

  function getAssetCount(releases, tag, assetName) {
    const release = releases.find((item) => item.tag_name === tag);
    const asset = release?.assets.find((item) => item.name === assetName);
    if (!asset) {
      throw new Error(`Release asset not found: ${tag}/${assetName}`);
    }
    return asset.download_count;
  }

  getReleases()
    .then((releases) => {
      let total = 0;
      let totalIsComplete = true;

      countElements.forEach((element) => {
        try {
          const count = getAssetCount(
            releases,
            element.dataset.releaseTag,
            element.dataset.assetName,
          );
          element.textContent = `Jumlah unduhan: ${formatCount(count)}`;
          if (totalElement) total += count;
        } catch (error) {
          totalIsComplete = false;
          element.textContent = "Jumlah unduhan tidak tersedia";
          console.error(error);
        }
      });

      if (totalElement) {
        totalElement.textContent = totalIsComplete
          ? `Jumlah unduhan seluruh aplikasi: ${formatCount(total)}`
          : "Jumlah unduhan seluruh aplikasi tidak tersedia";
      }
    })
    .catch((error) => {
      console.error("Could not load app download counts.", error);
      countElements.forEach((element) => {
        element.textContent = "Jumlah unduhan tidak tersedia";
      });
      if (totalElement) {
        totalElement.textContent = "Jumlah unduhan seluruh aplikasi tidak tersedia";
      }
    });
})();
