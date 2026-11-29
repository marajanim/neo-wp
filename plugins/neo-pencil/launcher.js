(() => {
  const selector = '.neo-pencil-launcher, #wp-admin-bar-neo-pencil > a';

  function editUrl(anchor) {
    const url = new URL(anchor.href, location.href);
    if (!url.searchParams.has('neo-pencil')) return null;
    url.hash = location.hash;
    return url;
  }

  function syncLinks() {
    document.querySelectorAll(selector).forEach((anchor) => {
      const url = editUrl(anchor);
      if (url) anchor.href = url.href;
    });
  }

  document.addEventListener('click', (event) => {
    const anchor = event.target.closest(selector);
    if (!anchor) return;
    const url = editUrl(anchor);
    if (!url) return;
    event.preventDefault();
    location.assign(url.href);
  });

  window.addEventListener('hashchange', syncLinks);
  syncLinks();
})();
