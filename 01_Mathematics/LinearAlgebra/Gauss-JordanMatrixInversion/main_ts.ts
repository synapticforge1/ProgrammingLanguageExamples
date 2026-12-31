// Rosetta Code: Gauss-Jordan matrix inversion - https://rosettacode.org/wiki/Gauss-Jordan_matrix_inversion
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the output follows main_py.py (the standard, D5): numpy-style brackets, "[[" and " [" row starts, "]]" at the end, one space between width-10 values.
type Matrix = number[][];

function toReducedRowEchelonForm(matrix: Matrix): Matrix {
    let lead = 0;
    const rowCount = matrix.length;
    const colCount = matrix[0].length;
    const result = matrix.map(row => [...row]); // Deep copy

    for (let r = 0; r < rowCount; r++) {
        if (colCount <= lead) return result;
        let i = r;
        while (result[i][lead] === 0) {
            i++;
            if (rowCount === i) {
                i = r;
                lead++;
                if (colCount === lead) return result;
            }
        }

        // Swap rows
        [result[i], result[r]] = [result[r], result[i]];

        let div = result[r][lead];
        if (div !== 0) {
            result[r] = result[r].map(val => val / div);
        }

        for (let k = 0; k < rowCount; k++) {
            if (k !== r) {
                let mult = result[k][lead];
                result[k] = result[k].map((val, idx) => val - result[r][idx] * mult);
            }
        }
        lead++;
    }
    return result;
}

function inverse(matrix: Matrix): Matrix {
    const n = matrix.length;
    // Create augmented matrix [A | I]
    const aug: Matrix = matrix.map((row, i) => {
        const identityRow = Array(n).fill(0);
        identityRow[i] = 1;
        return [...row, ...identityRow];
    });

    const rref = toReducedRowEchelonForm(aug);

    // Extract the right half [I | A^-1]
    return rref.map(row => row.slice(n));
}

function printf(matrix: Matrix, title: string): void {
    console.log(title + "\n");
    const n = matrix.length;
    const lines = matrix.map((row, r) =>
        (r === 0 ? "[[" : " [") + row.map(val => val.toFixed(6).padStart(10, " ")).join(" ") + (r === n - 1 ? "]]" : "]")
    );
    console.log(lines.join("\n") + "\n");
}

(function main() {
    const a = [
        [1.0, 2.0, 3.0],
        [4.0, 1.0, 6.0],
        [7.0, 8.0, 9.0]
    ];
    printf(inverse(a), "Inverse of A is :");

    const b = [
        [ 2.0, -1.0,  0.0],
        [-1.0,  2.0, -1.0],
        [ 0.0, -1.0,  2.0]
    ];
    printf(inverse(b), "Inverse of B is :");
})();