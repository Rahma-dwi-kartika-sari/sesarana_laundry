
const CACHE_NAME = 'sesarana-admin-v2';
const PAGE_CACHE = `${CACHE_NAME}-pages`;
const ASSET_CACHE = `${CACHE_NAME}-assets`;

const OFFLINE_PAGES = [
    '/admin/dashboard',
    '/admin/orders',
    '/admin/orders/create',
    '/admin/services'
];

// Normalisasi URL agar parameter query tidak menyebabkan cache miss.
function getCacheKey(url) {
    return new Request(`${url.origin}${url.pathname}`);
}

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

// Menghapus cache halaman ketika logout.
self.addEventListener('message', (event) => {
    if (event.data?.type === 'CLEAR_ADMIN_CACHE') {
        event.waitUntil(caches.delete(PAGE_CACHE));
    }
});

self.addEventListener('fetch', (event) => {
    const request = event.request;
    const url = new URL(request.url);

    if (request.method !== 'GET') return;

    // Aset eksternal: CSS, JavaScript, font.
    if (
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
                    await cache.put(request, response.clone());
                }

                return response;
            } catch {
                return cached || Response.error();
            }
        })());

        return;
    }

    if (url.origin !== self.location.origin) return;

    // Cache aset lokal agar halaman tetap memiliki CSS dan JS.
    if (
        ['style', 'script', 'font', 'image'].includes(request.destination)
    ) {
        event.respondWith((async () => {
            const cache = await caches.open(ASSET_CACHE);
            const cached = await cache.match(request);

            const networkFetch = fetch(request).then(response => {
                if (response.ok) {
                    cache.put(request, response.clone());
                }
                return response;
            });

            if (cached) {
                event.waitUntil(networkFetch.catch(() => {}));
                return cached;
            }

            try {
                return await networkFetch;
            } catch {
                return Response.error();
            }
        })());

        return;
    }

    // Penanganan navigasi halaman admin.
    if (
        request.mode === 'navigate' &&
        OFFLINE_PAGES.includes(url.pathname)
    ) {
        event.respondWith((async () => {
            const cache = await caches.open(PAGE_CACHE);
            const cacheKey = getCacheKey(url);

            try {
                const response = await fetch(request);

                // Cache hanya halaman admin yang berhasil dimuat.
                if (
                    response.ok &&
                    response.type === 'basic'
                ) {
                    await cache.put(
                        cacheKey,
                        response.clone()
                    );
                }

                return response;

            } catch (error) {
                // Cari halaman berdasarkan pathname,
                // tanpa memperhatikan query parameter.
                const cached = await cache.match(cacheKey);

                if (cached) return cached;

                // Jika halaman tujuan belum dicache,
                // coba tampilkan dashboard.
                const dashboard = await cache.match(
                    new Request(
                        `${self.location.origin}/admin/dashboard`
                    )
                );

                if (dashboard) return dashboard;

                // Fallback jika belum ada halaman admin yang dicache.
                return new Response(`
                    <!DOCTYPE html>
                    <html lang="id">
                    <head>
                        <meta charset="UTF-8">
                        <meta name="viewport"
                            content="width=device-width, initial-scale=1">
                        <title>SESARANA - Offline</title>
                        <style>
                            body {
                                font-family: Arial, sans-serif;
                                padding: 30px;
                                background: #f8fafc;
                                color: #1e293b;
                            }
                            .container {
                                max-width: 500px;
                                margin: 50px auto;
                                background: white;
                                padding: 25px;
                                border-radius: 12px;
                            }
                            a {
                                display: block;
                                margin-top: 15px;
                                color: #2563eb;
                            }
                        </style>
                    </head>
                    <body>
                        <div class="container">
                            <h2>SESARANA Laundry</h2>
                            <h3>Koneksi sedang offline</h3>
                            <p>
                                Halaman ini belum tersedia dalam cache.
                                Pesanan yang disimpan secara offline
                                tetap berada di penyimpanan lokal.
                            </p>
                            <p>
                                Silakan sambungkan internet untuk
                                membuka halaman ini pertama kali.
                            </p>
                            <button onclick="location.reload()">
                                Coba Lagi
                            </button>
                        </div>
                    </body>
                    </html>
                `, {
                    status: 200,
                    headers: {
                        'Content-Type': 'text/html; charset=utf-8'
                    }
                });
            }
        })());
    }
});