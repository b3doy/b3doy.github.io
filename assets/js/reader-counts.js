(() => {
  const elements = [...document.querySelectorAll("[data-reader-count]")];
  if (!elements.length) return;

  async function getCount(element) {
    const path = encodeURIComponent(element.dataset.path);
    const url = `${element.dataset.counterBase}/counter/${path}.json`;
    const response = await fetch(url);
    if (response.status === 404) return "0";
    if (!response.ok) {
      throw new Error(`GoatCounter returned ${response.status} for ${element.dataset.path}`);
    }

    const result = await response.json();
    return result.count ?? "0";
  }

  elements.forEach(async (element) => {
    try {
      const count = await getCount(element);
      element.textContent = `Dibaca ${count} kali`;
    } catch (error) {
      element.textContent = "Jumlah pembaca belum tersedia";
      console.error("Could not load the story view count.", error);
    }
  });
})();
