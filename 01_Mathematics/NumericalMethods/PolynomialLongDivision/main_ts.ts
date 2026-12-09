function degree(poly: number[]): number {
        for (let i = poly.length - 1; i >= 0; i--) {
            if (poly[i] !== 0) return i;
        }
        return -1;
    }
    
    function polyDiv(N: number[], D: number[]): [number[], number[]] {
        const dD = degree(D);
        if (dD < 0) throw new Error("Division by zero");
        
        const q: number[] = new Array(N.length).fill(0);
        const r = [...N];
        let dN = degree(N);
    
        while (dN >= dD) {
            const mult = r[dN] / D[dD];
            q[dN - dD] = mult;
            for (let i = 0; i <= dD; i++) {
                r[dN - dD + i] -= mult * D[i];
            }
            dN = degree(r);
        }
    
        return [q.slice(0, degree(q) + 1), r.slice(0, dN + 1)];
    }
    
    (function main() {
        console.log("POLYNOMIAL LONG DIVISION");
        const N = [-42.0, 0.0, -12.0, 1.0];
        const D = [-3.0, 1.0, 0.0, 0.0];
        console.log(`[${N}] / [${D}] =`);
        const [quotient, remainder] = polyDiv(N, D);
        console.log(`[${quotient}] remainder [${remainder}]`);
    })()