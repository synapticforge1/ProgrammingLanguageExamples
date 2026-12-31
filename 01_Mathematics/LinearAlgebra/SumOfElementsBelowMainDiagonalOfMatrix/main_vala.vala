// Rosetta Code: Sum of elements below main diagonal of matrix - https://rosettacode.org/wiki/Sum_of_elements_below_main_diagonal_of_matrix
// Transliterated from main_rs.rs (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
int sum_below_main_diagonal (int[,] matrix, int n) {
    int sum = 0;
    for (int row = 1; row < n; row++) {
        for (int col = 0; col < row; col++) {
            sum += matrix[row, col];
        }
    }
    return sum;
}

void main () {
    int[,] matrix = {
        { 1, 3, 7, 8, 10 },
        { 2, 4, 16, 14, 4 },
        { 3, 1, 9, 18, 11 },
        { 12, 14, 17, 18, 20 },
        { 7, 1, 3, 9, 5 }
    };
    print ("%d\n", sum_below_main_diagonal (matrix, 5));
}
