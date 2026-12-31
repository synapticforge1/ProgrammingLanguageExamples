// Rosetta Code: Reduced row echelon form - https://rosettacode.org/wiki/Reduced_row_echelon_form
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data and output format (one "[a, b, c, d]" line per row with %.1f like main_py.py, no original matrix print, the negative zeros kept). See ATTRIBUTION.md.
typealias Matrix = Array<DoubleArray>

/* changes the matrix to RREF 'in place' */
fun Matrix.toReducedRowEchelonForm() {
    var lead = 0
    val rowCount = this.size
    val colCount = this[0].size
    for (r in 0 until rowCount) {
        if (colCount <= lead) return
        var i = r

        while (this[i][lead] == 0.0) {
            i++
            if (rowCount == i) {
                i = r
                lead++
                if (colCount == lead) return
            }
        }

        val temp = this[i]
        this[i] = this[r]
        this[r] = temp

        if (this[r][lead] != 0.0) {
           val div = this[r][lead]
           for (j in 0 until colCount) this[r][j] /= div
        }

        for (k in 0 until rowCount) {
            if (k != r) {
                val mult = this[k][lead]
                for (j in 0 until colCount) this[k][j] -= this[r][j] * mult
            }
        }

        lead++
    }
}

fun Matrix.printf() {
    for (row in this) {
        println(row.joinToString(", ", "[", "]") { String.format(java.util.Locale.ROOT, "%.1f", it) })
    }
}

fun main(args: Array<String>) {
    val m = arrayOf(
        doubleArrayOf( 1.0, 2.0, -1.0, -4.0),
        doubleArrayOf( 2.0, 3.0, -1.0, -11.0),
        doubleArrayOf(-2.0, 0.0, -3.0,  22.0)
    )
    m.toReducedRowEchelonForm()
    m.printf()
}
