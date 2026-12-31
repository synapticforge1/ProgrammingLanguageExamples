// Rosetta Code: Matrix multiplication - https://rosettacode.org/wiki/Matrix_multiplication
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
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

function printMatrix(m: Matrix): void {
    for (const row of m) {
        const formattedRow = row
            .map(val => val.toFixed(2).padStart(8)) // 8 char width, 2 decimal places
            .join(", ");
        console.log(`[${formattedRow}]`);
    }
}

(function main(): void {
    const m1: Matrix = [
        [-1.0,  1.0,  4.0],
        [ 6.0, -4.0,  2.0],
        [-3.0,  5.0,  0.0],
        [ 3.0,  7.0, -2.0]
    ];

    const m2: Matrix = [
        [-1.0,  1.0,  4.0,  8.0],
        [ 6.0,  9.0, 10.0,  2.0],
        [11.0, -4.0,  5.0, -3.0]
    ];

    printMatrix(matrixMultiply(m1, m2));
}).call(this)