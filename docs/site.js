const preview = document.querySelector('#preview');
const tabs = document.querySelectorAll('.picker button');
for (const button of tabs) {
  button.addEventListener('click', () => {
    for (const b of tabs) b.setAttribute('aria-pressed', String(b === button));
    preview.alt = button.dataset.alt;
    preview.src = 'assets/' + button.dataset.img + '.png';
    document.querySelector('#large').href = preview.src;
  });
}
const copy = document.getElementById('copy');
let reset;
copy.addEventListener('click', async () => {
  const digest = document.getElementById('digest');
  clearTimeout(reset);
  try {
    await navigator.clipboard.writeText(digest.textContent);
    copy.textContent = 'コピーしました';
  } catch {
    const selection = window.getSelection();
    selection.selectAllChildren(digest);
    copy.textContent = '選択済み・手動でコピー';
  }
  reset = setTimeout(() => {copy.textContent = 'コピー';}, 3500);
});
