// Rosetta Code: One of n lines in a file - https://rosettacode.org/wiki/One_of_n_lines_in_a_file
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Park-Miller "minstd" generator, the same in every language: state starts at 1.
var state = 1L

fun randrange(n: Int): Int {
    state = state * 48271 % 2147483647
    return (state % n).toInt()
}

fun oneOfN(n: Int): Int {
    var choice = 1
    for (i in 2..n) {
        if (randrange(i) == 0) choice = i
    }
    return choice
}

fun main(args: Array<String>) {
    val n = 10
    val freqs = IntArray(n)
    val reps = 1_000_000
    repeat(reps) {
        val num = oneOfN(n)
        freqs[num - 1]++
    }
    println(freqs.joinToString(", ", "[", "]"))
}
