// Rosetta Code: Power set - https://rosettacode.org/wiki/Power_set
// Adapted from the Rosetta Code Kotlin solution (GFDL 1.3), updated for the shared subset order (lists, last element split off). See ATTRIBUTION.md.
// purely functional & lazy version, leveraging recursion and Sequences (a.k.a. streams)
fun <T> List<T>.subsets(): Sequence<List<T>> =
    when (size) {
        0 -> sequenceOf(emptyList())
        else -> {
            val head = last()
            val tail = this - head
            tail.subsets() + tail.subsets().map { it + head }
        }
    }

fun main() {
    val s = listOf(0, 1, 2, 3)
    val all = s.subsets().toList()
    for (e in s.indices) {
        println("r: %-55s e: %d".format(all.take(1 shl e).toString(), s[e]))
    }
    println("\npowersetlist($s) =\n  $all")
}
