// Rosetta Code: Polynomial long division - https://rosettacode.org/wiki/Polynomial_long_division
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the output follows main_py.py (the standard, D5): the lists print with ", " and the indents, and the results with ".0" on a whole number (fmt).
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
        console.log(`  [${N.join(", ")}] / [${D.join(", ")}] =`);
        const [quotient, remainder] = polyDiv(N, D);
        const fmt = (p: number[]) => p.map(x => Number.isInteger(x) ? x.toFixed(1) : String(x)).join(", ");
        console.log(` [${fmt(quotient)}] remainder [${fmt(remainder)}]`);
    })()