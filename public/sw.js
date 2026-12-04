
const CACHE_NAME = 'sesarana-admin-v1';
const PAGE_CACHE = `${CACHE_NAME}-pages`;
const ASSET_CACHE = `${CACHE_NAME}-assets`;

// Halaman admin yang akan disimpan setelah berhasil dibuka online.
const OFFLINE_PAGES = [
    '/admin/dashboard',
    '/admin/orders',
    '/admin/orders/create',
    '/admin/services'
];

self.addEventListener('install', (event) => {
    event.waitUntil(self.skipWaiting());
});

self.addEventListener('activate', (event) => {
    event.waitUntil((async () => {
        const keys = await caches.keys();

        await Promise.all(
            keys
                .filter(key =>
                    key.startsWith('sesarana-admin-') &&
                    key !== PAGE_CACHE &&
                    key !== ASSET_CACHE
                )
                .map(key => caches.delete(key))
        );

        await self.clients.claim();
    })());
});

// Menghapus cache halaman admin ketika logout.
self.addEventListener('message', (event) => {
    if (event.data?.type === 'CLEAR_ADMIN_CACHE') {
        event.waitUntil(caches.delete(PAGE_CACHE));
    }
});

self.addEventListener('fetch', (event) => {
    const request = event.request;
    const url = new URL(request.url);

    // Cache aset eksternal seperti CSS, JavaScript, dan font.
    if (
        request.method === 'GET' &&
        url.origin !== self.location.origin &&
        ['style', 'script', 'font'].includes(request.destination)
    ) {
        event.respondWith((async () => {
            const cache = await caches.open(ASSET_CACHE);
            const cached = await cache.match(request);

            if (cached) return cached;

            try {
                const response = await fetch(request);

                if (response.ok || response.type === 'opaque') {
                    cache.put(request, response.clone()).catch(() => {});
                }

                return response;
            } catch (error) {
                return cached || Response.error();
            }
        })());

        return;
    }

    // Hanya cache halaman GET dari domain sendiri.
    if (
        request.method !== 'GET' ||
        url.origin !== self.location.origin
    ) {
        return;
    }

    if (
        request.mode === 'navigate' &&
        OFFLINE_PAGES.includes(url.pathname)
    ) {
        event.respondWith((async () => {
            const cache = await caches.open(PAGE_CACHE);

            try {
                const response = await fetch(request);

                if (response.ok && response.type === 'basic') {
                    await cache.put(request, response.clone());
                }

                return response;
            } catch (error) {
                const cached = await cache.match(request);

                if (cached) return cached;

                const dashboard = await cache.match('/admin/dashboard');

                if (dashboard) return dashboard;

                return new Response(
                    `<!DOCTYPE html>
                    <html lang="id">
                    <head>
                        <meta charset="UTF-8">
                        <meta name="viewport" content="width=device-width, initial-scale=1">
                        <title>SESARANA Offline</title>
                    </head>
                    <body style="font-family:Arial;padding:30px">
                        <h2>SESARANA Laundry sedang offline</h2>
                        <p>
                            Halaman ini belum pernah dibuka ketika online.
                            Silakan buka halaman tersebut terlebih dahulu
                            saat koneksi tersedia.
                        </p>
                    </body>
                    </html>`,
                    {
                        status: 200,
                        headers: {
                            'Content-Type': 'text/html; charset=utf-8'
                        }
                    }
                );
            }
        })());
    }
});