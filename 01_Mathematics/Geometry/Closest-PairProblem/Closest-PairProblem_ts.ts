#! deno run
import * as math from 'npm:mathjs';
import { random, seed } from 'npm:random-js';

const n: number = 1e6;
const scale: number = 100.0;

class XY {
    x: number;
    y: number;
    key: number;

    constructor(x: number, y: number, key: number = 0) {
        this.x = x;
        this.y = y;
        this.key = key;
    }
}

function d(p1: XY, p2: XY): number {
    return math.hypot(p2.x - p1.x, p2.y - p1.y);
}

function closest_pair(s: XY[]): [XY, XY] | null {
    if (s.length < 2) {
        throw new Error("2 points required");
    }
    let dxi: number | null = null;
    for (let i = 1; i <= s.length; i++) {
        const rp = i % s.length;
        const xi = s[rp];
        dxi = 2 * scale;
        for (let p = 0; p < s.length; p++) {
            if (p !== rp) {
                const dq = d(xi, s[p]);
                if (dq < dxi) {
                    dxi = dq;
                }
            }
        }
        const invB = 3 / dxi;
        const mx = Math.floor(scale * invB) + 1;
        const hm: { [key: number]: number } = {};
        for (let ip = 0; ip < s.length; ip++) {
            const p = s[ip];
            const key = Math.floor(p.x * invB) * mx + Math.floor(p.y * invB);
            s[ip].key = key;
            hm[key] = (hm[key] || 0) + 1;
        }
        const s2: XY[] = [];
        const nx = [-mx - 1, -mx, -mx + 1, -1, 0, 1, mx - 1, mx, mx + 1];
        for (let i = 0; i < s.length; i++) {
            const p = s[i];
            let nn = 0;
            for (const ofs of nx) {
                nn += hm[p.key + ofs] || 0;
                if (nn > 1) {
                    s2.push(s[i]);
                    break;
                }
            }
        }
        if (!s2.length) {
            break;
        }
        s = s2;
    }
    const invB = 1 / dxi!;
    const mx = Math.floor(scale * invB) + 1;
    const hm: { [key: number]: number[] } = {};
    for (let i = 0; i < s.length; i++) {
        const p = s[i];
        const key = Math.floor(p.x * invB) * mx + Math.floor(p.y * invB);
        s[i].key = key;
        if (!hm[key]) {
            hm[key] = [];
        }
        hm[key].push(i);
    }
    let min_dist = scale * 2;
    let p1: XY | null = null;
    let p2: XY | null = null;
    for (let ip = 0; ip < s.length; ip++) {
        const p = s[ip];
        for (const ofs of nx) {
            const iqList = hm[p.key + ofs] || [];
            for (const iq of iqList) {
                if (ip !== iq) {
                    const d1 = d(p, s[iq]);
                    if (d1 < min_dist) {
                        min_dist = d1;
                        p1 = p;
                        p2 = s[iq];
                    }
                }
            }
        }
    }
    return p1 && p2 ? [p1, p2] : null;
}

seed(Date.now());
const engine = random();
const points: XY[] = Array.from({ length: n }, () => new XY(engine.real(0, scale), engine.real(0, scale)));
const result = closest_pair(points);
if (result) {
    const [p1, p2] = result;
    console.log(p1, p2);
    console.log("distance:", d(p1, p2));
}


