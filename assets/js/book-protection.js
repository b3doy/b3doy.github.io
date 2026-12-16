function isBookContent(target) {
  const element =
    target instanceof Element ? target : target && target.parentElement;
  return element instanceof Element && Boolean(element.closest(".book-content"));
}

for (const eventName of ["copy", "cut", "contextmenu", "selectstart"]) {
  document.addEventListener(eventName, (event) => {
    if (isBookContent(event.target)) {
      event.preventDefault();
    }
  });
}

document.addEventListener("keydown", (event) => {
  if (!(event.ctrlKey || event.metaKey)) {
    return;
  }
  if (!["a", "c", "x"].includes(event.key.toLowerCase())) {
    return;
  }

  const selection = window.getSelection();
  if (
    isBookContent(event.target) ||
    (selection && isBookContent(selection.anchorNode))
  ) {
    event.preventDefault();
  }
});
