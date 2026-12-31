// Rosetta Code: Cholesky decomposition - https://rosettacode.org/wiki/Cholesky_decomposition
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: padStart(9) instead of padEnd(9), so the numbers are right-aligned as in main_py.py (f"{x:9.5f}").
function printMatrix(a: number[][]): void {
    for (const row of a) {
        console.log(row.map(val => val.toFixed(5).padStart(9)).join(', '));
    }
}

function cholesky(a: number[][]): number[][] {
    const n = a.length;
    const ret: number[][] = Array(n).fill(0).map(() => Array(n).fill(0));
    for (let r = 0; r < n; r++) {
        for (let c = 0; c <= r; c++) {
            if (c === r) {
                const sum = ret[c].slice(0, c).reduce((acc, val) => acc + val * val, 0);
                ret[c][c] = Math.sqrt(a[c][c] - sum);
            } else {
                const sum = ret[r].slice(0, c).reduce((acc, val, i) => acc + val * ret[c][i], 0);
                ret[r][c] = (a[r][c] - sum) / ret[c][c];
            }
        }
    }
    return ret;
}

(function main() {
    const test1: number[][] = [
        [25.0, 15.0, -5.0],
        [15.0, 18.0, 0.0],
        [-5.0, 0.0, 11.0]
    ];

    const test2: number[][] = [
        [18.0, 22.0, 54.0, 42.0],
        [22.0, 70.0, 86.0, 62.0],
        [54.0, 86.0, 174.0, 134.0],
        [42.0, 62.0, 134.0, 106.0]
    ];

    const chol1 = cholesky(test1);
    const chol2 = cholesky(test2);

    console.log("Test 1: ");
    printMatrix(test1);
    console.log();
    console.log("Lower Cholesky 1: ");
    printMatrix(chol1);
    console.log();
    console.log("Test 2: ");
    printMatrix(test2);
    console.log();
    console.log("Lower Cholesky 2: ");
    printMatrix(chol2);
})();