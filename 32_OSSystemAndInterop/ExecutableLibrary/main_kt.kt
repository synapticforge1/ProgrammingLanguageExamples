// Rosetta Code: Executable library - https://rosettacode.org/wiki/Executable_library
// Transliterated from main_java.java (Rosetta Code has no Kotlin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Single file (D42): this one file holds both parts of the task, the hailstone library functions with their own demo, and the client that uses them.

// ---- the library ----
fun hailstone(start: Long): List<Long> {
    var n = start
    val seq = ArrayList<Long>()
    seq.add(n)
    while (n > 1) {
        n = if (n and 1L == 1L) 3 * n + 1 else n / 2
        seq.add(n)
    }
    return seq
}

// The library's own demo.
fun libraryMain() {
    val h = hailstone(27)
    println("hailstone(27) has ${h.size} elements, starts with ${h.take(4)} and ends with ${h.takeLast(4)}.")
    var maxLen = 0
    var maxN = 0L
    for (i in 1L until 100000L) {
        val len = hailstone(i).size
        if (len > maxLen) { maxLen = len; maxN = i }
    }
    println("Maximum length $maxLen was found for hailstone($maxN) for numbers <100,000")
}

// ---- the client ----
fun main() {
    libraryMain()

    val upto = 100000
    val freq = HashMap<Int, Int>()
    for (n in 1 until upto) freq.merge(hailstone(n.toLong()).size, 1, Int::plus)
    var bestLen = 0
    var best = 0
    for ((k, v) in freq) if (v > best) { best = v; bestLen = k }
    println("The length of hailstone sequence that is most common for\nhailstone(n) where 1<=n<$upto, is $bestLen. It occurs $best times.")
}
