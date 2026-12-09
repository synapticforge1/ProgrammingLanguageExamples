interface XY {
    x: number;
    y: number;
    key: number;
}

function distance(p1: XY, p2: XY): number {
    return Math.sqrt(Math.pow(p2.x - p1.x, 2) + Math.pow(p2.y - p1.y, 2));
}

function closestPair(s: XY[]): [XY, XY] | null {
    if (s.length < 2) {
        throw new Error("2 points required");
    }
    let dxi = 0;
    const scale = 100;
    for (let j = 1; j <= s.length; j++) {
        const rp = j % s.length;
        const xi = s[rp];
        dxi = 2 * scale;
        for (let p = 0; p < s.length; p++) {
            if (p !== rp) {
                const dq = distance(xi, s[p]);
                if (dq < dxi) {
                    dxi = dq;
                }
            }
        }
        const invB = 3 / dxi;
        const mx = Math.floor(scale * invB) + 1;
        const hm = new Map<number, number>();
        for (let ip = 0; ip < s.length; ip++) {
            const p = s[ip];
            const key = Math.floor(p.x * invB) * mx + Math.floor(p.y * invB);
            s[ip].key = key;
            hm.set(key, (hm.get(key) || 0) + 1);
        }
        const s2: XY[] = [];
        const nx = [-mx - 1, -mx, -mx + 1, -1, 0, 1, mx - 1, mx, mx + 1];
        for (let i = 0; i < s.length; i++) {
            const p = s[i];
            let nn = 0;
            for (const ofs of nx) {
                const key = p.key + ofs;
                nn += hm.get(key) || 0;
                if (nn > 1) {
                    s2.push(s[i]);
                    break;
                }
            }
        }
        if (s2.length === 0) {
            break;
        }
        s = s2.slice();
    }
    const invB2 = 1 / dxi;
    const mx2 = Math.floor(scale * invB2) + 1;
    const hm2 = new Map<number, number[]>();
    for (let i = 0; i < s.length; i++) {
        const p = s[i];
        const key = Math.floor(p.x * invB2) * mx2 + Math.floor(p.y * invB2);
        s[i].key = key;
        if (!hm2.has(key)) {
            hm2.set(key, []);
        }
        hm2.get(key)!.push(i);
    }
    let minDist = scale * 2;
    let p1: XY | null = null;
    let p2: XY | null = null;
    const nx2 = [-mx2 - 1, -mx2, -mx2 + 1, -1, 0, 1, mx2 - 1, mx2, mx2 + 1];
    for (let ip = 0; ip < s.length; ip++) {
        const p = s[ip];
        for (const ofs of nx2) {
            const key = p.key + ofs;
            const indices = hm2.get(key);
            if (indices) {
                for (const iq of indices) {
                    if (ip !== iq) {
                        const d1 = distance(p, s[iq]);
                        if (d1 < minDist) {
                            minDist = d1;
                            p1 = p;
                            p2 = s[iq];
                        }
                    }
                }
            }
        }
    }
    return p1 && p2 ? [p1, p2] : null;
}

(function main() {
    const scale = 100;
    const n = 1e6;
    const points: XY[] = Array.from({ length: n }, () => ({
        x: Math.random() * scale,
        y: Math.random() * scale,
        key: 0
    }));
    const result = closestPair(points);
    if (result) {
        const [p1, p2] = result;
        console.log(`Point 1: {X: ${p1.x}, Y: ${p1.y}}`);
        console.log(`Point 2: {X: ${p2.x}, Y: ${p2.y}}`);
        console.log(`Distance: ${distance(p1, p2)}`);
    }
})();