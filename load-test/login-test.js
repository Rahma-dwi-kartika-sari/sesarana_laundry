
import http from 'k6/http';
import { check, sleep } from 'k6';

export const options = {
    vus: Number(__ENV.VUS || 1),
    duration: __ENV.DURATION || '20s',
};

export default function () {
    const response = http.get('http://127.0.0.1:8000/admin/login');

    check(response, {
        'Status halaman Login adalah 200': (r) => r.status === 200,
        'Halaman menampilkan SESARANA': (r) => r.body.includes('SESARANA'),
    });

    sleep(1);
}
