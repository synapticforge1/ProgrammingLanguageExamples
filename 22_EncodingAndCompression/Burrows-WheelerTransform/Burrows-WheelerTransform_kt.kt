fun compareStrings(a: Any, b: Any): Int {
    val aa = a as String
    val bb = b as String
    return aa.compareTo(bb)
}

fun bwt(s: String): String? {
    val stx = '\u0002'
    val etx = '\u0003'
    if (s.contains(stx) || s.contains(etx)) return null
    val ss = "$stx$s$etx"
    val len = ss.length
    val table = Array(len) { ss.substring(it) + ss.substring(0, it) }
    table.sortWith(Comparator(::compareStrings))
    return String(table.map { it.last() }.toCharArray())
}

fun ibwt(r: String): String {
    val len = r.length
    var table = Array(len) { "" }
    for (i in 0 until len) {
        table = Array(len) { r[it] + table[it] }
        table.sortWith(Comparator(::compareStrings))
    }
    return table.first { it.endsWith('\u0003') }.substring(1, len - 1)
}

fun makePrintable(s: String): String {
    return s.replace('\u0002', '^').replace('\u0003', '|')
}

fun main() {
    val tests = arrayOf(
        "banana",
        "appellee",
        "dogwood",
        "TO BE OR NOT TO BE OR WANT TO BE OR NOT?",
        "SIX.MIXED.PIXIES.SIFT.SIXTY.PIXIE.DUST.BOXES",
        "\u0002ABC\u0003"
    )
    for (test in tests) {
        val t = makePrintable(test)
        println(t)
        print(" --> ")
        val r = bwt(test)
        if (r == null) {
            println("ERROR: String can't contain STX or ETX")
        } else {
            val printableR = makePrintable(r)
            println(printableR)
            val s = ibwt(r)
            val printableS = makePrintable(s)
            println(" --> $printableS\n")
        }
    }
}