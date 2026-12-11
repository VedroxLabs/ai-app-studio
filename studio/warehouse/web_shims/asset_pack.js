// Serves this app's assets/ from one packed file (assets.pack.json), so the
// warehouse artifact stays under its file limit. Patches fetch() and the
// src of <audio>/<video>; everything else loads as usual.
{
  const base = new URL('.', document.baseURI).pathname;
  const urls = {};
  let pack = null;
  const ready = fetch('assets.pack.json').then(r => r.json()).then(p => { pack = p; });
  const keyOf = u => {
    try {
      const p = new URL(u, document.baseURI);
      if (p.origin !== location.origin || !p.pathname.startsWith(base + 'assets/')) return null;
      const k = decodeURIComponent(p.pathname.slice(base.length));
      return k;
    } catch (e) { return null; }
  };
  const bytes = k => {
    const s = atob(pack[k]); const a = new Uint8Array(s.length);
    for (let i = 0; i < s.length; i++) a[i] = s.charCodeAt(i);
    return a;
  };
  const blobUrl = k => urls[k] || (urls[k] = URL.createObjectURL(new Blob([bytes(k)])));
  const realFetch = window.fetch.bind(window);
  window.fetch = async (input, init) => {
    const k = keyOf(typeof input === 'string' || input instanceof URL ? String(input) : input.url);
    if (k) {
      await ready;
      if (k in pack) return new Response(bytes(k), { status: 200 });
    }
    return realFetch(input, init);
  };
  const d = Object.getOwnPropertyDescriptor(HTMLMediaElement.prototype, 'src');
  Object.defineProperty(HTMLMediaElement.prototype, 'src', {
    get() { return d.get.call(this); },
    set(v) {
      const k = keyOf(v);
      if (!k) return d.set.call(this, v);
      if (pack) return d.set.call(this, k in pack ? blobUrl(k) : v);
      ready.then(() => d.set.call(this, k in pack ? blobUrl(k) : v));
    },
  });
}
