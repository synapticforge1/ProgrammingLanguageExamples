// Rosetta Code: Sum of elements below main diagonal of matrix - https://rosettacode.org/wiki/Sum_of_elements_below_main_diagonal_of_matrix
// Transliterated from main_cpp.cpp (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio;

T sumBelowDiagonal(T)(const T[][] matrix) {
    T sum = 0;
    foreach (y; 0 .. matrix.length)
        for (size_t x = 0; x < matrix[y].length && x < y; x++)
            sum += matrix[y][x];
    return sum;
}

void main() {
    int[][] matrix = [
        [1, 3, 7, 8, 10],
        [2, 4, 16, 14, 4],
        [3, 1, 9, 18, 11],
        [12, 14, 17, 18, 20],
        [7, 1, 3, 9, 5]
    ];
    writeln(sumBelowDiagonal(matrix));
}
