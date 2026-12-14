// Rosetta Code: Multi-dimensional array - https://rosettacode.org/wiki/Multi-dimensional_array
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
type Matrix = number[][];

/**
 * Formats a 1D array to match NumPy/Rust output: [1 2 3 4]
 */
function formatVector(v: number[]): string {
    return `[${v.join(" ")}]`;
}

/**
 * Formats a 2D array to match NumPy/Rust output:
 * [[1 2]
 * [3 4]]
 */
function printMatrix(name: string, matrix: Matrix): void {
    console.log(`${name}:`);
    const rows = matrix.map(row => ` [${row.join(" ")}]`);
    // Join rows with a newline and adjust the first bracket
    const formatted = `[${rows.join("\n").trimStart()}]`;
    console.log(formatted);
    console.log(""); // Matches the empty line in Python/Rust
}

/**
 * Equivalent to np.reshape(-1)
 * Default behavior is Row-Major (C-style)
 */
function reshape(matrix: Matrix): number[] {
    return matrix.flat();
}

/**
 * Equivalent to np.reshape(-1, order='F')
 * Iterates through columns first, then rows.
 */
function reshapeOrderF(matrix: Matrix): number[] {
    const rows = matrix.length;
    const cols = matrix[0].length;
    const result: number[] = [];

    for (let j = 0; j < cols; j++) {
        for (let i = 0; i < rows; i++) {
            result.push(matrix[i][j]);
        }
    }
    return result;
}

// Main Logic
const a: Matrix = [[1, 2], [3, 4]];
const b: Matrix = [[1, 2], [3, 4]];

printMatrix("a", a);
printMatrix("b", b);

const reshapedA = reshape(a);
console.log("reshaped a:");
console.log(formatVector(reshapedA));
console.log("");

const reshapedB = reshape(b);
console.log("reshaped b:");
console.log(formatVector(reshapedB));
console.log("");

const reshapedBOrderA = reshapeOrderF(b);
console.log("reshaped b order a:");
console.log(formatVector(reshapedBOrderA));