
(function () {
    const DB_NAME = 'sesarana_offline_db';
    const STORE_NAME = 'pending_orders';

    let syncInProgress = false;

    // ==========================================
    // 1. MEMBUKA DATABASE INDEXEDDB
    // ==========================================

    function openDb() {
        return new Promise((resolve, reject) => {
            const request = indexedDB.open(DB_NAME, 1);

            request.onupgradeneeded = () => {
                const db = request.result;

                if (!db.objectStoreNames.contains(STORE_NAME)) {
                    db.createObjectStore(STORE_NAME, {
                        keyPath: 'id'
                    });
                }
            };

            request.onsuccess = () => resolve(request.result);
            request.onerror = () => reject(request.error);

            request.onblocked = () => {
                reject(new Error(
                    'Database IndexedDB sedang diblokir.'
                ));
            };
        });
    }

    // ==========================================
    // 2. NOTIFIKASI OFFLINE
    // ==========================================

    function showNotice(message) {
        let notice = document.getElementById('offlineNotice');

        if (!notice) {
            notice = document.createElement('div');
            notice.id = 'offlineNotice';

            notice.style.cssText = `
                position: fixed;
                right: 20px;
                bottom: 20px;
                z-index: 9999;
                max-width: 360px;
                padding: 14px 18px;
                border-radius: 10px;
                background: #eaf7fc;
                color: #17445b;
                border: 1px solid #b8dced;
                box-shadow: 0 4px 15px rgba(0,0,0,.12);
                font-size: 13px;
            `;

            document.body.appendChild(notice);
        }

        notice.textContent = message;
        notice.style.display = 'block';
    }

    function hideNotice() {
        const notice = document.getElementById('offlineNotice');

        if (notice) {
            notice.style.display = 'none';
        }
    }

    // ==========================================
    // 3. MEMBACA ANTREAN PESANAN
    // ==========================================

    async function getPendingOrders() {
        const db = await openDb();

        return new Promise((resolve, reject) => {
            const transaction = db.transaction(
                STORE_NAME,
                'readonly'
            );

            const request = transaction
                .objectStore(STORE_NAME)
                .getAll();

            request.onsuccess = () => {
                resolve(request.result || []);
            };

            request.onerror = () => {
                reject(request.error);
            };

            transaction.oncomplete = () => db.close();
            transaction.onerror = () => db.close();
            transaction.onabort = () => db.close();
        });
    }

    // ==========================================
    // 4. MENYIMPAN PESANAN KE INDEXEDDB
    // ==========================================

    async function savePendingOrder(form) {
        const formData = new FormData(form);
        const entries = [];

        for (const [key, value] of formData.entries()) {
            if (typeof value === 'string') {
                entries.push([key, value]);
            }
        }

        const item = {
            id: window.crypto?.randomUUID
                ? window.crypto.randomUUID()
                : `${Date.now()}-${Math.random()}`,

            action: form.action,
            method: form.method.toUpperCase(),
            entries: entries,
            createdAt: new Date().toISOString()
        };

        const db = await openDb();

        try {
            await new Promise((resolve, reject) => {
                const transaction = db.transaction(
                    STORE_NAME,
                    'readwrite'
                );

                transaction.objectStore(STORE_NAME).add(item);

                transaction.oncomplete = resolve;

                transaction.onerror = () => {
                    reject(transaction.error);
                };

                transaction.onabort = () => {
                    reject(
                        transaction.error ||
                        new Error('Penyimpanan pesanan dibatalkan.')
                    );
                };
            });
        } finally {
            db.close();
        }

        const pending = await getPendingOrders();

        console.log('[OFFLINE] Data berhasil disimpan:', item);

        showNotice(
            `Pesanan tersimpan di antrean lokal. Total antrean: ${pending.length}`
        );
    }

    // ==========================================
    // 5. MENGHAPUS PESANAN DARI ANTREAN
    // ==========================================

    async function deletePendingOrder(id) {
        const db = await openDb();

        try {
            await new Promise((resolve, reject) => {
                const transaction = db.transaction(
                    STORE_NAME,
                    'readwrite'
                );

                transaction.objectStore(STORE_NAME).delete(id);

                transaction.oncomplete = resolve;

                transaction.onerror = () => {
                    reject(transaction.error);
                };

                transaction.onabort = () => {
                    reject(transaction.error);
                };
            });
        } finally {
            db.close();
        }
    }

    // ==========================================
    // 6. SINKRONISASI PESANAN KE SERVER
    // ==========================================

    async function syncPendingOrders() {
        if (!navigator.onLine || syncInProgress) {
            return;
        }

        syncInProgress = true;

        try {
            const pendingOrders = await getPendingOrders();

            if (pendingOrders.length === 0) {
                hideNotice();
                return;
            }

            showNotice(
                `Sedang menyinkronkan ${pendingOrders.length} pesanan...`
            );

            for (const item of pendingOrders) {
                const body = new URLSearchParams();

                item.entries.forEach(([key, value]) => {
                    body.append(key, value);
                });

                try {
                    const response = await fetch(item.action, {
                        method: item.method,
                        credentials: 'same-origin',

                        headers: {
                            'Content-Type':
                                'application/x-www-form-urlencoded;charset=UTF-8',

                            'Accept': 'text/html',

                            'X-Requested-With': 'XMLHttpRequest'
                        },

                        body: body.toString(),
                        redirect: 'follow'
                    });

                    const finalPath = new URL(response.url).pathname;

                    // Laravel mengarahkan pesanan berhasil
                    // ke halaman detail /admin/orders/{id}.
                    const successfulOrder =
                        response.ok &&
                        /^\/admin\/orders\/\d+$/.test(finalPath);

                    if (successfulOrder) {
                        await deletePendingOrder(item.id);

                        console.log(
                            '[OFFLINE] Pesanan berhasil disinkronkan:',
                            item.id
                        );
                    } else {
                        showNotice(
                            `Sinkronisasi belum berhasil (HTTP ${response.status}). Pesanan tetap berada dalam antrean.`
                        );

                        console.error(
                            '[OFFLINE] Sinkronisasi gagal:',
                            response.status,
                            response.url
                        );

                        return;
                    }

                } catch (error) {
                    console.error(
                        '[OFFLINE] Kesalahan sinkronisasi:',
                        error
                    );

                    showNotice(
                        'Koneksi terputus. Pesanan tetap tersimpan dalam antrean.'
                    );

                    return;
                }
            }

            const remaining = await getPendingOrders();

            if (remaining.length === 0) {
                showNotice(
                    'Sinkronisasi berhasil. Semua pesanan sudah dikirim ke server.'
                );

                setTimeout(hideNotice, 5000);
            }

        } catch (error) {
            console.error('[OFFLINE] Sync error:', error);

            showNotice(
                'Terjadi kesalahan saat melakukan sinkronisasi.'
            );

        } finally {
            syncInProgress = false;
        }
    }

    // ==========================================
    // 7. EVENT DELEGATION FORM PESANAN
    // ==========================================

    function setupOfflineForm() {
        console.log('[OFFLINE] Event delegation form siap.');

        document.addEventListener('submit', async function (event) {
            const orderForm = event.target;

            // Hanya menangani form tambah pesanan.
            if (
                !orderForm ||
                orderForm.id !== 'createOrderForm'
            ) {
                return;
            }

            console.log('[OFFLINE] Form submit terdeteksi.');

            console.log(
                '[OFFLINE] Status koneksi:',
                navigator.onLine
            );

            // Jika online, biarkan Laravel memproses form.
            if (navigator.onLine) {
                console.log(
                    '[OFFLINE] Mode online. Submit normal.'
                );

                return;
            }

            // Cegah pengiriman form normal.
            event.preventDefault();
            event.stopImmediatePropagation();

            console.log('[OFFLINE] Submit normal dicegah.');

            const submitButton =
                orderForm.querySelector('[type="submit"]');

            if (submitButton) {
                submitButton.disabled = true;
            }

            try {
                console.log(
                    '[OFFLINE] Menyimpan pesanan ke IndexedDB...'
                );

                await savePendingOrder(orderForm);

                console.log(
                    '[OFFLINE] Pesanan berhasil masuk antrean.'
                );

            } catch (error) {
                console.error(
                    '[OFFLINE] Gagal menyimpan pesanan:',
                    error
                );

                alert(
                    'Pesanan gagal disimpan secara offline. Jangan tutup halaman.'
                );

            } finally {
                if (submitButton) {
                    submitButton.disabled = false;
                }
            }

        }, true);
    }

    // ==========================================
    // 8. REGISTRASI SERVICE WORKER
    // ==========================================

    async function registerServiceWorker() {
        if (!('serviceWorker' in navigator)) {
            console.warn(
                '[OFFLINE] Browser tidak mendukung Service Worker.'
            );

            return;
        }

        const isLocal =
            location.hostname === 'localhost' ||
            location.hostname === '127.0.0.1';

        if (location.protocol !== 'https:' && !isLocal) {
            return;
        }

        try {
            await navigator.serviceWorker.register('/sw.js');

            console.log('[OFFLINE] Service Worker terdaftar.');

        } catch (error) {
            console.error(
                '[OFFLINE] Service Worker gagal:',
                error
            );
        }
    }

    // ==========================================
    // 9. PEMBERSIHAN CACHE SAAT LOGOUT
    // ==========================================

    function setupLogoutHandler() {
        document.querySelectorAll('form').forEach(form => {
            if (form.action.includes('/admin/logout')) {
                form.addEventListener('submit', () => {
                    navigator.serviceWorker?.controller?.postMessage({
                        type: 'CLEAR_ADMIN_CACHE'
                    });
                });
            }
        });
    }

    // ==========================================
    // 10. EVENT KONEKSI INTERNET
    // ==========================================

    function setupConnectionEvents() {
        window.addEventListener('online', function () {
            showNotice(
                'Koneksi kembali. Memulai sinkronisasi...'
            );

            syncPendingOrders();
        });

        window.addEventListener('offline', function () {
            showNotice(
                'Koneksi terputus. Mode offline aktif.'
            );
        });
    }

    // ==========================================
    // 11. INISIALISASI APLIKASI
    // ==========================================

    async function initializeOffline() {
        console.log('[OFFLINE] Inisialisasi offline dimulai.');

        setupOfflineForm();

        setupLogoutHandler();

        setupConnectionEvents();

        await registerServiceWorker();

        if (navigator.onLine) {
            syncPendingOrders();
        } else {
            try {
                const pending = await getPendingOrders();

                showNotice(
                    `Mode offline aktif. ${pending.length} pesanan menunggu sinkronisasi.`
                );

            } catch (error) {
                console.error(
                    '[OFFLINE] Gagal membaca antrean:',
                    error
                );
            }
        }
    }

    // Jalankan inisialisasi setelah script siap.
    if (document.readyState === 'loading') {
        document.addEventListener(
            'DOMContentLoaded',
            initializeOffline,
            { once: true }
        );
    } else {
        initializeOffline();
    }

})();