// Rosetta Code: Order disjoint list items - https://rosettacode.org/wiki/Order_disjoint_list_items
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.

const val NULL = "\u0000"

fun orderDisjointList(m: String, n: String): String {
    val nList = n.split(' ')
    // first replace the first occurrence of items of 'n' in 'm' with the NULL character
    // which we can safely assume won't occur in 'm' naturally
    var p = m
    for (item in nList) p = p.replaceFirst(item, NULL)
    // now successively replace the NULLs with items from nList
    val mList = p.split(NULL)
    val sb = StringBuilder()
    for (i in 0 until nList.size) sb.append(mList[i], nList[i])
    return sb.append(mList.last()).toString()
}

// whitespace-separated words if the text has a space, else single characters (re-joined with spaces)
fun spaced(s: String): String =
    if (' ' in s) s else s.toList().joinToString(" ")

fun main() {
    val m = arrayOf(
        "the cat sat on the mat",
        "the cat sat on the mat",
        "ABCABCABC", "ABCABDABE", "AB", "AB", "ABBA",
        "", "A", "AB", "ABBA", "ABAB", "ABAB", "ABCCBA", "ABCCBA"
    )
    val n = arrayOf(
        "mat cat",
        "cat mat",
        "CACA", "EADA", "B", "BA", "BA",
        "", "A", "", "AB", "AB", "BABA", "ACAC", "CACA"
    )
    for (i in 0 until m.size) {
        val ms = spaced(m[i])
        val ns = spaced(n[i])
        println("Data M: ${("'$ms'").padEnd(24)} Order N: ${("'$ns'").padEnd(9)} -> M' '${orderDisjointList(ms, ns)}'")
    }
}
