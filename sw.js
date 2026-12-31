const CACHE_NAME = 'edgar-cycling-v32';
const APP_SHELL = [
  './',
  './index.html',
  './manifest.json',
  './sesiones/sesiones.json'
];

const AUDIO_EXT_RE = /\.(mp3|wav|m4a|ogg|aac|flac)(\?.*)?$/i;

self.addEventListener('install', (event) => {
  event.waitUntil(
    caches.open(CACHE_NAME).then((cache) => cache.addAll(APP_SHELL))
  );
  self.skipWaiting();
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches.keys().then((keys) =>
      Promise.all(keys.filter((k) => k !== CACHE_NAME).map((k) => caches.delete(k)))
    )
  );
  self.clients.claim();
});

self.addEventListener('fetch', (event) => {
  const req = event.request;
  if (req.method !== 'GET') return;

  const url = new URL(req.url);

  // Nunca cachear audios pesados (MP3/WAV/M4A/etc.) ni peticiones externas
  if (AUDIO_EXT_RE.test(url.pathname) || req.destination === 'audio') {
    return;
  }

  // Estrategia Network-First con fallback a caché para el app shell y JSON/CSV
  event.respondWith(
    fetch(req, { cache: 'no-store' })
      .then((res) => {
        if (res && res.status === 200 && url.origin === self.location.origin) {
          const clone = res.clone();
          caches.open(CACHE_NAME).then((cache) => cache.put(req, clone));
        }
        return res;
      })
      .catch(() => caches.match(req))
  );
});
