// Rosetta Code: Sum of elements below main diagonal of matrix - https://rosettacode.org/wiki/Sum_of_elements_below_main_diagonal_of_matrix
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
function sumOfElementsBelowMainDiagonalOfMatrix(matrix: number[][]): number {
        let sum = 0;
        for (let row = 1; row < matrix.length; row++) {
            for (let col = 0; col < row; col++) {
                sum += matrix[row][col];
            }
        }
        return sum;
    }
    
(function main(): void {
        const matrix: number[][] = [
            [1, 3, 7, 8, 10],
            [2, 4, 16, 14, 4],
            [3, 1, 9, 18, 11],
            [12, 14, 17, 18, 20],
            [7, 1, 3, 9, 5]
        ];
    
        const result = sumOfElementsBelowMainDiagonalOfMatrix(matrix);
        console.log(result);
})()  