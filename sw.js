// 오프라인 지원: 처음 한 번 인터넷으로 열면 필요한 파일을 모두 저장하고,
// 그 다음부터는 저장본을 먼저 보여줌(캐시 우선). 인터넷이 있으면 뒤에서 조용히 새 버전으로 갱신.
const CACHE = 'ewd-v30';
const FILES = ['./', 'index.html', 'ewd-offline.html', 'manifest.webmanifest', 'icon-192.png', 'icon-512.png'];

self.addEventListener('install', e => {
  e.waitUntil(caches.open(CACHE).then(c => c.addAll(FILES)).then(() => self.skipWaiting()));
});
self.addEventListener('activate', e => {
  e.waitUntil((async () => {
    for (const k of await caches.keys()) if (k !== CACHE) await caches.delete(k);
    await self.clients.claim();
    for (const c of await self.clients.matchAll()) c.postMessage('cached');
  })());
});
self.addEventListener('fetch', e => {
  const req = e.request;
  if (req.method !== 'GET' || new URL(req.url).origin !== location.origin) return;
  e.respondWith((async () => {
    const cache = await caches.open(CACHE);
    const hit = await cache.match(req, { ignoreSearch: true })
             || (req.mode === 'navigate' ? await cache.match('index.html') : undefined);
    const update = fetch(req).then(res => { if (res.ok) cache.put(req, res.clone()); return res; }).catch(() => undefined);
    if (hit) { e.waitUntil(update); return hit; }
    return (await update) || new Response('오프라인 상태예요.', { status: 503, headers: { 'Content-Type': 'text/plain; charset=utf-8' } });
  })());
});
