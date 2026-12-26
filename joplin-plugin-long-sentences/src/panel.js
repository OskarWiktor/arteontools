/* global webviewApi */

document.addEventListener('click', (event) => {
  const button = event.target.closest('button[data-start]');
  if (!button) return;
  webviewApi.postMessage({ start: Number(button.dataset.start), end: Number(button.dataset.end) });
});
