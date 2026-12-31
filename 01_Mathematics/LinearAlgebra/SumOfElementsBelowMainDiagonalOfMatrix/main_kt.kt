// Rosetta Code: Sum of elements below main diagonal of matrix - https://rosettacode.org/wiki/Sum_of_elements_below_main_diagonal_of_matrix
// Transliterated from main_rs.rs (Rosetta Code has no Kotlin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
fun sumOfElementsBelowMainDiagonal(matrix: List<List<Int>>): Int {
    var sum = 0
    for (row in 1 until matrix.size) {
        for (col in 0 until row) {
            sum += matrix[row][col]
        }
    }
    return sum
}

fun main() {
    val matrix = listOf(
        listOf(1, 3, 7, 8, 10),
        listOf(2, 4, 16, 14, 4),
        listOf(3, 1, 9, 18, 11),
        listOf(12, 14, 17, 18, 20),
        listOf(7, 1, 3, 9, 5),
    )
    println(sumOfElementsBelowMainDiagonal(matrix))
}
