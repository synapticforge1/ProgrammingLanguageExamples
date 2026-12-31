// Original benchmark from this collection (not a Rosetta Code task): Nsieve
// Transliterated from main_py.py (not a Rosetta Code task). See ATTRIBUTION.md.
fun nsieve(n: Int) {
    var count = 0
    val flags = BooleanArray(n)
    for (i in 2 until n) {
        if (!flags[i]) {
            count++
            var j = i shl 1
            while (j < n) {
                flags[j] = true
                j += i
            }
        }
    }
    println("Primes up to %8d %8d".format(n, count))
}

fun main(args: Array<String>) {
    val n = if (args.isNotEmpty()) args[0].toInt() else 4
    for (i in 0 until 3) nsieve(10000 shl (n - i))
}
