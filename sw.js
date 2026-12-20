/* Service worker de NightCash (antes Mamamía): deja abrir la app sin internet.
   Solo guarda la propia app y la librería de Supabase (versión fija). Las
   peticiones a la API de Supabase no pasan por aquí: tus datos nunca quedan en
   esta caché, sino en la copia local que maneja index.html. */

const CACHE = "nightcash-app-v1";
const LIB = "https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.120.0/dist/umd/supabase.js";
const APP = ["./", "./manifest.webmanifest", "./icon-512.png"];

self.addEventListener("install", (e) => {
  e.waitUntil((async () => {
    const c = await caches.open(CACHE);
    await Promise.all([
      ...APP.map((u) => c.add(u).catch(() => {})),
      c.add(new Request(LIB, { mode: "cors", credentials: "omit" })).catch(() => {}),
    ]);
    await self.skipWaiting();
  })());
});

self.addEventListener("activate", (e) => {
  e.waitUntil((async () => {
    for (const k of await caches.keys()) if (k !== CACHE) await caches.delete(k);
    await self.clients.claim();
  })());
});

self.addEventListener("fetch", (e) => {
  const req = e.request;
  if (req.method !== "GET") return;
  const url = new URL(req.url);

  // Librería con versión fija: no cambia nunca, así que primero la caché.
  if (url.href === LIB) {
    e.respondWith((async () => {
      const guardada = await caches.match(LIB);
      if (guardada) return guardada;
      const res = await fetch(req);
      if (res.ok) (await caches.open(CACHE)).put(LIB, res.clone());
      return res;
    })());
    return;
  }

  if (url.origin !== self.location.origin) return;
  // Solo la página y los archivos fijos de la app; nada más del mismo origen pasa por la caché.
  const esApp = req.mode === "navigate" || APP.some((u) => new URL(u, self.location).pathname === url.pathname);
  if (!esApp) return;

  // La app: primero la red (para tener siempre la última versión) y, sin conexión, la caché.
  e.respondWith((async () => {
    try {
      const res = await fetch(req);
      if (res.ok) {
        const c = await caches.open(CACHE);
        await c.put(req.mode === "navigate" ? "./" : req, res.clone());
      }
      return res;
    } catch (err) {
      const guardada = await caches.match(req.mode === "navigate" ? "./" : req, { ignoreSearch: true });
      if (guardada) return guardada;
      throw err;
    }
  })());
});
