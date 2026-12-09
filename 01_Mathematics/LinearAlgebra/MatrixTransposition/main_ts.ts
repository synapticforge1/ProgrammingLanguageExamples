function transpose<T>(m: T[][]): T[][] {
        if (m.length === 0) return [];
        return m[0].map((_, colIndex) => m.map(row => row[colIndex]));
}

function printMatrix<T>(label: string, matrix: T[][]): void {
        console.log(`${label}:`);
        if (matrix.length === 0) {
        console.log("[]");
        return;
        }
        matrix.forEach(row => {
        console.log(`  [ ${row.join(", ")} ]`);
        });
        console.log(""); // New line for spacing
}

(function main() {
        const lls = [[1, 2, 3], [4, 5, 6], [7, 8, 9]];

        printMatrix("Original", lls);
        printMatrix("Transposed", transpose(lls));
})();