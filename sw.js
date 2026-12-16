/* Notes du manche : garde une copie de l'app pour qu'elle s'ouvre aussi sans connexion.
   Toujours le réseau d'abord (les mises à jour arrivent tout de suite), la copie seulement en secours. */
const CACHE = 'notes-du-manche-v1';
const BASE = ['./', 'index.html', 'manifest.webmanifest', 'icones/icone-192.png', 'icones/icone-512.png'];

self.addEventListener('install', e => {
  e.waitUntil(caches.open(CACHE).then(c => c.addAll(BASE)).then(() => self.skipWaiting()));
});

self.addEventListener('activate', e => {
  e.waitUntil(caches.keys()
    .then(keys => Promise.all(keys.filter(k => k !== CACHE).map(k => caches.delete(k))))
    .then(() => self.clients.claim()));
});

self.addEventListener('fetch', e => {
  const r = e.request;
  if (r.method !== 'GET' || r.url.includes('__ping') || !/^https?:/.test(r.url)) return;
  e.respondWith(
    fetch(r).then(res => {
      if (res.ok || res.type === 'opaque') {
        const copy = res.clone();
        caches.open(CACHE).then(c => c.put(r, copy));
      }
      return res;
    }).catch(() => caches.match(r, { ignoreSearch: true })
      .then(hit => hit || (r.mode === 'navigate' ? caches.match('index.html') : Response.error())))
  );
});
