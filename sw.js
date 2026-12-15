/* Gaza directory app worker.
   - Pages: fresh from the internet; on a very slow or missing connection the last saved copy opens.
   - The site's own files: shown from the device at once and refreshed in the background.
   - Libraries and fonts (fixed versions): kept on the device.
   - Public listings: fresh first, last saved copy without internet. Staff requests are never saved.
   - Map tiles already seen: kept 30 days. Photos are left to the browser's own cache. */
const V = "v1";
const PAGES = "dir-pages-" + V, STATIC = "dir-static-" + V, LIBS = "dir-libs-" + V, DATA = "dir-data-" + V, TILES = "dir-tiles-" + V;
const KEEP = [PAGES, STATIC, LIBS, DATA, TILES];
const OWN = ["/cover-gaza.jpg", "/gaza-map.svg", "/beonline-b.jpg", "/app/icon-192.png", "/manifest.webmanifest"];
const CDN = [
  "https://unpkg.com/leaflet@1.9.4/dist/leaflet.css",
  "https://unpkg.com/leaflet@1.9.4/dist/leaflet.js",
  "https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.45.4/dist/umd/supabase.js",
];
const LIB_HOSTS = ["unpkg.com", "cdn.jsdelivr.net", "fonts.googleapis.com", "fonts.gstatic.com"];
const PUBLIC_TABLES = /^\/rest\/v1\/(directory_businesses|directory_categories|directory_photos|directory_ads|categories|vendors)$/;
const TILE_AGE = 30 * 24 * 3600 * 1000;

self.addEventListener("install", (e) => {
  const add = (name, urls, opt) => caches.open(name).then((c) => Promise.all(urls.map((u) => fetch(u, opt).then((r) => r.ok && c.put(u, r)).catch(() => {}))));
  e.waitUntil(Promise.all([add(PAGES, ["/"]), add(STATIC, OWN), add(LIBS, CDN, { mode: "cors", credentials: "omit" })]));
  self.skipWaiting();
});
self.addEventListener("activate", (e) => {
  e.waitUntil(caches.keys().then((ks) => Promise.all(ks.filter((k) => !KEEP.includes(k)).map((k) => caches.delete(k)))).then(() => self.clients.claim()));
});

async function trim(name, max) {
  const c = await caches.open(name), ks = await c.keys();
  for (let i = 0; i < ks.length - max; i++) await c.delete(ks[i]);
}

/* Internet first; if it fails, or takes longer than `wait` while a saved copy exists, use the saved copy. */
async function freshFirst(e, name, key, wait, max) {
  const c = await caches.open(name);
  const saved = await c.match(key, { ignoreVary: true });
  const net = fetch(e.request).then(async (r) => {
    if (r.ok) { await c.put(key, r.clone()).catch(() => {}); trim(name, max).catch(() => {}); }
    return r;
  });
  e.waitUntil(net.catch(() => {}));
  if (!saved) return net;
  const late = new Promise((r) => setTimeout(() => r(saved), wait));
  return Promise.race([net.then((r) => (r.status >= 500 ? saved : r)).catch(() => saved), late]);
}

const OFFLINE =
  '<!doctype html><html lang="ar" dir="rtl"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>دليل غزة</title>' +
  '<body style="margin:0;min-height:100vh;display:grid;place-items:center;background:#0c2a45;color:#ffd45a;font-family:Tahoma,sans-serif;text-align:center"><div><h2>لا يوجد اتصال بالإنترنت</h2>' +
  '<p style="color:#fff">افتح الدليل مرة أخرى عند عودة الاتصال.</p><button onclick="location.reload()" style="font:inherit;padding:12px 24px;border-radius:12px;border:0;background:#ffd45a;color:#0c2a45;font-weight:700">إعادة المحاولة</button></div></body></html>';

self.addEventListener("fetch", (e) => {
  const req = e.request;
  if (req.method !== "GET") return;
  const url = new URL(req.url);

  if (url.origin === self.location.origin) {
    if (req.mode === "navigate") {
      e.respondWith(freshFirst(e, PAGES, url.pathname, 5000, 12).catch(() => new Response(OFFLINE, { headers: { "content-type": "text/html; charset=utf-8" } })));
    } else if (OWN.includes(url.pathname) || url.pathname.startsWith("/app/")) {
      e.respondWith((async () => {
        const c = await caches.open(STATIC), hit = await c.match(url.pathname);
        const net = fetch(req).then(async (r) => { if (r.status === 200) await c.put(url.pathname, r.clone()); return r; });
        if (!hit) return net;
        e.waitUntil(net.catch(() => {}));
        return hit;
      })());
    }
    return;
  }

  if (LIB_HOSTS.includes(url.hostname)) {
    e.respondWith((async () => {
      const c = await caches.open(LIBS), hit = await c.match(url.href, { ignoreVary: true });
      if (hit) return hit;
      const r = await fetch(url.href, { mode: "cors", credentials: "omit" });
      if (r.ok) c.put(url.href, r.clone()).then(() => trim(LIBS, 40)).catch(() => {});
      return r;
    })().catch(() => Response.error()));
    return;
  }

  if (url.hostname.endsWith(".supabase.co") && PUBLIC_TABLES.test(url.pathname)) {
    const key = req.headers.get("apikey");
    if (!key || req.headers.get("authorization") !== "Bearer " + key) return; // signed-in staff: straight to the internet
    e.respondWith(freshFirst(e, DATA, url.href, 8000, 20));
    return;
  }

  if (url.hostname === "tile.openstreetmap.org") {
    e.respondWith((async () => {
      const c = await caches.open(TILES), hit = await c.match(url.href, { ignoreVary: true });
      if (hit && Date.now() - Number(hit.headers.get("x-saved")) < TILE_AGE) return hit;
      try {
        const r = await fetch(url.href, { mode: "cors", credentials: "omit" });
        if (!r.ok) return hit || r;
        const h = new Headers(r.headers); h.set("x-saved", String(Date.now()));
        const copy = new Response(await r.blob(), { status: 200, headers: h });
        c.put(url.href, copy.clone()).then(() => trim(TILES, 500)).catch(() => {});
        return copy;
      } catch (err) { return hit || Response.error(); }
    })());
  }
});
