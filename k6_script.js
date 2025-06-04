import http from 'k6/http';
import { check, sleep } from 'k6';

export let options = {
    stages: [
        { duration: '10s', target: 10 },
        { duration: '30s', target: 150 },
        { duration: '10s', target: 5 },
    ]
}

export default function () {
    let res = http.get('http://10.6.5.116:Port/');
    check(res, {
        'status was 200': (r) => r.status === 200,
        'response time is < 500ms': (r) => r.timings.duration < 500,
    });
    sleep(1);
}