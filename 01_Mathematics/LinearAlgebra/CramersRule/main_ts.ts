// Rosetta Code: Cramer's rule - https://rosettacode.org/wiki/Cramer's_rule
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the results print through fmt, so a whole number shows as 2.0, as main_py.py prints it (the standard, D5).
function fmt(x: number): string {
    const s = String(x);
    return /[.e]/.test(s) ? s : s + '.0';
}

type Vector = number[];
type Matrix = Vector[];

function range(n: number): number[] {
    return Array.from({ length: n }, (_, i) => i);
}

function johnsonTrotter(n: number): [number[][], number[]] {
    const p: number[] = range(n);  // permutation
    const q: number[] = range(n);  // inverse permutation
    const d: number[] = new Array(n).fill(-1);  // direction = 1 or -1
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
        for (let j = 0; j < sigmas[i].length; j++) prod *= m[j][sigmas[i][j]];
        sum += signs[i] * prod;
    }
    return sum;
}

function cramer(m: Matrix, d: Vector): Vector {
    const divisor = determinant(m);
    const numerators: Matrix[] = m.map(() => m.map(row => [...row]));
    const v: Vector = new Array(m.length);
    for (let i = 0; i < m.length; i++) {
        for (let j = 0; j < m.length; j++) numerators[i][j][i] = d[j];
    }
    for (let i = 0; i < m.length; i++) v[i] = determinant(numerators[i]) / divisor;
    return v;
}

(function main() {
    const m: Matrix = [
        [2, -1,  5,  1],
        [3,  2,  2, -6],
        [1,  3,  3, -1],
        [5, -2, -3,  3]
    ];
    const d: Vector = [-3, -32, -47, 49];
    const [w, x, y, z] = cramer(m, d);
    console.log(`w = ${fmt(w)}, x = ${fmt(x)}, y = ${fmt(y)}, z = ${fmt(z)}`);
})();