// Increment the cache version when the published app files change.
const CACHE_NAME = "apptaskanri-pwa-v6";
const APP_SHELL = [
    "./",
    "./index.html",
    "./manifest.webmanifest",
    "./apptaskanri.js",
    "./qtloader.js",
    "./icons/kokeko-192.png",
    "./icons/kokeko-512.png"
];

self.addEventListener("install", event => {
    event.waitUntil(
        caches.open(CACHE_NAME)
            .then(cache => cache.addAll(APP_SHELL))
            .then(() => self.skipWaiting())
    );
});

self.addEventListener("activate", event => {
    event.waitUntil(
        caches.keys()
            .then(cacheNames => Promise.all(
                cacheNames
                    .filter(name => name.startsWith("apptaskanri-pwa-") && name !== CACHE_NAME)
                    .map(name => caches.delete(name))
            ))
            .then(() => self.clients.claim())
    );
});

self.addEventListener("fetch", event => {
    const request = event.request;
    const url = new URL(request.url);

    if (request.method !== "GET" || url.origin !== self.location.origin
            || request.headers.has("range")) {
        return;
    }

    event.respondWith((async () => {
        const cache = await caches.open(CACHE_NAME);

        if (request.mode === "navigate") {
            try {
                const response = await fetch(request);
                if (response.ok) {
                    event.waitUntil(cache.put("./index.html", response.clone()));
                }
                return response;
            } catch (error) {
                const cachedPage = await cache.match(request)
                    || await cache.match("./index.html")
                    || await cache.match("./");
                if (cachedPage) {
                    return cachedPage;
                }
                throw error;
            }
        }

        const cachedResponse = await cache.match(request);
        if (cachedResponse) {
            return cachedResponse;
        }

        const response = await fetch(request);
        if (response.ok) {
            event.waitUntil(
                cache.put(request, response.clone()).catch(error => {
                    console.warn("Could not cache app resource:", request.url, error);
                })
            );
        }
        return response;
    })());
});
