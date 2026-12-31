// Rosetta Code: LU decomposition - https://rosettacode.org/wiki/LU_decomposition
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: printMatrix no longer prints a blank line after each title, so the output matches main_py.py (the standard, D5).
type Vector = number[];
type Matrix = Vector[];

function matrixMultiply(a: Matrix, b: Matrix): Matrix {
    const rows1 = a.length;
    const cols1 = a[0].length;
    const rows2 = b.length;
    const cols2 = b[0].length;

    if (cols1 !== rows2) {
        throw new Error("Matrix dimensions do not match for multiplication");
    }

    const result: Matrix = Array(rows1).fill(0).map(() => Array(cols2).fill(0));

    for (let i = 0; i < rows1; i++) {
        for (let j = 0; j < cols2; j++) {
            for (let k = 0; k < rows2; k++) {
                result[i][j] += a[i][k] * b[k][j];
            }
        }
    }

    return result;
}

function pivotize(m: Matrix): Matrix {
    const n = m.length;
    const im: Matrix = Array(n).fill(0).map(() => Array(n).fill(0));
    for (let i = 0; i < n; i++) im[i][i] = 1;

    for (let i = 0; i < n; i++) {
        let max = m[i][i];
        let row = i;
        for (let j = i; j < n; j++) {
            if (m[j][i] > max) {
                max = m[j][i];
                row = j;
            }
        }
        if (i !== row) {
            const t = im[i];
            im[i] = im[row];
            im[row] = t;
        }
    }
    return im;
}

function lu(a: Matrix): [Matrix, Matrix, Matrix] {
    const n = a.length;
    const l: Matrix = Array(n).fill(0).map(() => Array(n).fill(0));
    const u: Matrix = Array(n).fill(0).map(() => Array(n).fill(0));
    const p = pivotize(a);
    const a2 = matrixMultiply(p, a);

    for (let j = 0; j < n; j++) {
        l[j][j] = 1;
        for (let i = 0; i < j + 1; i++) {
            let sum = 0;
            for (let k = 0; k < i; k++) sum += u[k][j] * l[i][k];
            u[i][j] = a2[i][j] - sum;
        }
        for (let i = j; i < n; i++) {
            let sum2 = 0;
            for (let k = 0; k < j; k++) sum2 += u[k][j] * l[i][k];
            l[i][j] = (a2[i][j] - sum2) / u[j][j];
        }
    }
    return [l, u, p];
}

// Updated printMatrix to include brackets []
function printMatrix(title: string, m: Matrix, f: (n: number) => string): void {
    const n = m.length;
    console.log(`\n${title}`);
    for (let i = 0; i < n; i++) {
        const rowContent = m[i].map(f).join("  ");
        console.log(`[ ${rowContent} ]`); // Added brackets here
    }
}

function main() {
    const a1: Matrix = [
        [1, 3, 5],
        [2, 4, 7],
        [1, 1, 0]
    ];
    const [l1, u1, p1] = lu(a1);
    console.log("EXAMPLE 1:-");
    printMatrix("A:", a1, (n) => n.toFixed(0));
    printMatrix("L:", l1, (n) => n.toFixed(5).padStart(7));
    printMatrix("U:", u1, (n) => n.toFixed(5).padStart(8));
    printMatrix("P:", p1, (n) => n.toFixed(0));

    const a2: Matrix = [
        [11, 9, 24, 2],
        [1, 5, 2, 6],
        [3, 17, 18, 1],
        [2, 5, 7, 1]
    ];
    const [l2, u2, p2] = lu(a2);
    console.log("\nEXAMPLE 2:-");
    printMatrix("A:", a2, (n) => n.toFixed(0).padStart(2));
    printMatrix("L:", l2, (n) => n.toFixed(5).padStart(7));
    printMatrix("U:", u2, (n) => n.toFixed(5).padStart(8));
    printMatrix("P:", p2, (n) => n.toFixed(0));
}

main();