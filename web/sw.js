'use strict';

const CACHE = 'nadzhom-offline-v1';

// Cocokkan pemilihan varian CanvasKit di flutter_bootstrap.js agar hanya
// mengunduh satu varian (~5-7 MB) yang benar-benar dipakai browser ini.
// Catatan: ImageDecoder tidak tersedia di ServiceWorkerGlobalScope;
// Intl.v8BreakIterator hanya ada di engine V8/Chromium.
const USE_CHROMIUM_CK =
  typeof Intl !== 'undefined' &&
  typeof Intl.v8BreakIterator !== 'undefined' &&
  typeof Intl.Segmenter !== 'undefined';

const CK_FILES = new Set(
  USE_CHROMIUM_CK
    ? ['canvaskit/chromium/canvaskit.js', 'canvaskit/chromium/canvaskit.wasm']
    : ['canvaskit/canvaskit.js', 'canvaskit/canvaskit.wasm']
);

const UNHASHED_NETWORK_FIRST = new Set([
  'index.html',
  'flutter_bootstrap.js',
  'manifest.json',
  'version.json',
  'precache_manifest.json',
]);

const scopeUrl = (path) => new URL(path, self.registration.scope).href;

function shouldPrecache(url) {
  if (url === 'sw.js' || url.startsWith('assets/NOTICES')) return false;
  if (url.startsWith('canvaskit/')) return CK_FILES.has(url);
  return true;
}

let syncInFlight = null;

function syncPrecache() {
  if (!syncInFlight) {
    syncInFlight = _doSyncPrecache().finally(() => {
      syncInFlight = null;
    });
  }
  return syncInFlight;
}

async function _doSyncPrecache() {
  const cache = await caches.open(CACHE);
  const manifestUrl = scopeUrl('precache_manifest.json');
  const res = await fetch(manifestUrl, { cache: 'no-cache' });
  if (!res.ok) return;

  const manifestText = await res.text();
  const manifest = JSON.parse(manifestText);

  const oldHashes = {};
  const prev = await cache.match(manifestUrl);
  if (prev) {
    try {
      const oldManifest = await prev.json();
      for (const e of oldManifest.entries || []) oldHashes[e.url] = e.hash;
    } catch (_) {}
  }

  const keep = new Set([scopeUrl('./'), manifestUrl]);
  const toFetch = [];

  for (const entry of manifest.entries || []) {
    const href = scopeUrl(entry.url);
    const changed = oldHashes[entry.url] !== entry.hash;
    if (!shouldPrecache(entry.url)) {
      if (entry.url.startsWith('canvaskit/') && !changed) keep.add(href);
      continue;
    }
    keep.add(href);
    if (changed || !(await cache.match(href))) {
      toFetch.push({ href, urlHashed: !!entry.urlHashed });
    }
  }

  const rootHref = scopeUrl('./');
  if (oldHashes['index.html'] !== (manifest.entries || []).find((e) => e.url === 'index.html')?.hash || !(await cache.match(rootHref))) {
    toFetch.push({ href: rootHref, urlHashed: false });
  }

  await Promise.all(
    toFetch.map(async ({ href, urlHashed }) => {
      const r = await fetch(href, urlHashed ? undefined : { cache: 'no-cache' });
      if (r.ok) await cache.put(href, r);
    })
  );

  await cache.put(
    manifestUrl,
    new Response(manifestText, { headers: { 'Content-Type': 'application/json' } })
  );

  for (const req of await cache.keys()) {
    if (req.url.startsWith(self.registration.scope) && !keep.has(req.url)) {
      await cache.delete(req);
    }
  }
}

self.addEventListener('install', (event) => {
  event.waitUntil(syncPrecache().then(() => self.skipWaiting()));
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    (async () => {
      for (const key of await caches.keys()) {
        if (key !== CACHE) await caches.delete(key);
      }
      await self.clients.claim();
    })()
  );
});

async function networkFirst(req, fallbackUrls = []) {
  const cache = await caches.open(CACHE);
  try {
    const res = await fetch(req, { cache: 'no-cache' });
    if (res.ok) {
      await cache.put(req, res.clone());
      return res;
    }
  } catch (_) {}

  const hit = await cache.match(req);
  if (hit) return hit;
  for (const url of fallbackUrls) {
    const fb = await cache.match(url);
    if (fb) return fb;
  }
  return new Response('Offline', { status: 503, statusText: 'Offline' });
}

async function cacheFirst(req) {
  const cache = await caches.open(CACHE);
  const hit = await cache.match(req);
  if (hit) return hit;

  const res = await fetch(req);
  if (res.ok || res.type === 'opaque') {
    await cache.put(req, res.clone());
  }
  return res;
}

self.addEventListener('fetch', (event) => {
  const req = event.request;
  if (req.method !== 'GET') return;

  const url = new URL(req.url);

  if (url.origin === self.location.origin) {
    if (req.mode === 'navigate') {
      event.respondWith(networkFirst(req, [scopeUrl('./'), scopeUrl('index.html')]));
      event.waitUntil(syncPrecache().catch(() => {}));
      return;
    }

    const rel = url.href.startsWith(self.registration.scope)
      ? url.href.slice(self.registration.scope.length)
      : '';

    if (UNHASHED_NETWORK_FIRST.has(rel)) {
      event.respondWith(networkFirst(req));
      return;
    }

    event.respondWith(cacheFirst(req));
    return;
  }

  if (url.hostname === 'fonts.gstatic.com' || url.hostname === 'fonts.googleapis.com') {
    event.respondWith(cacheFirst(req));
  }
});
