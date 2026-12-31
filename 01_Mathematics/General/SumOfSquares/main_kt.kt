// Rosetta Code: Sum of squares - https://rosettacode.org/wiki/Sum_of_squares
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
enum class Summer {
    MAPPING {
        override fun sum(values: IntArray) = values.map {it * it}.sum()
    },
    SEQUENCING {
        override fun sum(values: IntArray) = values.asSequence().map {it * it}.sum()
    },
    FOLDING {
        override fun sum(values: IntArray) = values.fold(0) {acc, it -> acc + it * it}
    },
    FOR_LOOP {
        override fun sum(values: IntArray): Int {
            var sum = 0
            values.forEach { sum += it * it }
            return sum
        }
    },
    ;
    abstract fun sum(values: IntArray): Int
}

fun main() {
    val data = intArrayOf(1, 2, 3, 4, 5)
    println(Summer.MAPPING.sum(data))
    println(Summer.SEQUENCING.sum(data))
    println(Summer.FOLDING.sum(data))
    println(Summer.FOR_LOOP.sum(intArrayOf()))
}
