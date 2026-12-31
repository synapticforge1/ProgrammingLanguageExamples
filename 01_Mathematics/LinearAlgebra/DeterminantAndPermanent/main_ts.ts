// Rosetta Code: Determinant and permanent - https://rosettacode.org/wiki/Determinant_and_permanent
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the output follows main_py.py (the standard, D5): a whole number prints with ".0" (fmt), as Python prints a float.
function fmt(x: number): string {
    return Number.isInteger(x) ? x.toFixed(1) : String(x);
}

type Matrix = number[][];

function johnsonTrotter(n: number): [number[][], number[]] {
    const p: number[] = Array.from({ length: n }, (_, i) => i);  // permutation
    const q: number[] = Array.from({ length: n }, (_, i) => i);  // inverse permutation
    const d: number[] = Array(n).fill(-1);  // direction = 1 or -1
    let sign = 1;
    const perms: number[][] = [];
    const signs: number[] = [];

    function permute(k: number): void {
        if (k >= n) {
            perms.push([...p]);
            signs.push(sign);
            sign *= -1;
            return;
        }
        permute(k + 1);
        for (let i = 0; i < k; i++) {
            const z = p[q[k] + d[k]];
            p[q[k]] = z;
            p[q[k] + d[k]] = k;
            q[z] = q[k];
            q[k] += d[k];
            permute(k + 1);
        }
        d[k] *= -1;
    }

    permute(0);
    return [perms, signs];
}

function determinant(m: Matrix): number {
    const [sigmas, signs] = johnsonTrotter(m.length);
    let sum = 0;
    for (let i = 0; i < sigmas.length; i++) {
        let prod = 1;
        for (let j = 0; j < sigmas[i].length; j++) {
            prod *= m[j][sigmas[i][j]];
        }
        sum += signs[i] * prod;
    }
    return sum;
}

function permanent(m: Matrix): number {
    const [sigmas, _] = johnsonTrotter(m.length);
    let sum = 0;
    for (const sigma of sigmas) {
        let prod = 1;
        for (let i = 0; i < sigma.length; i++) {
            prod *= m[i][sigma[i]];
        }
        sum += prod;
    }
    return sum;
}

(function main() {
    const m1: Matrix = [
        [1]
    ];

    const m2: Matrix = [
        [1, 2],
        [3, 4]
    ];

    const m3: Matrix = [
        [2, 9, 4],
        [7, 5, 3],
        [6, 1, 8]
    ];

    const m4: Matrix = [
        [1,  2,  3,  4],
        [4,  5,  6,  7],
        [7,  8,  9, 10],     
        [10, 11, 12, 13]
    ];      

    const matrices = [m1, m2, m3, m4];
    for (const m of matrices) {
        console.log(`m${m.length} -> `);
        console.log(`  determinant = ${fmt(determinant(m))}`);
        console.log(`  permanent   = ${fmt(permanent(m))}\n`);
    }
})();