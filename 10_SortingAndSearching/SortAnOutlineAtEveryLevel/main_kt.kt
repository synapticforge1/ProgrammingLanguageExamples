// Rosetta Code: Sort an outline at every level - https://rosettacode.org/wiki/Sort_an_outline_at_every_level
// Transliterated from main_py.py (shared test data and output). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Node(val text: String, val level: Int, val parent: Int)

class Outline(text: String) {
    val nodes = mutableListOf<Node>()
    var indent = "    "

    // like the Python split_line: all-blank lines give (line, " ")
    private fun splitLine(line: String): Pair<String, String> {
        val i = line.indexOfFirst { it != ' ' && it != '\t' }
        return if (i < 0) Pair(line, " ") else Pair(line.substring(0, i), line.substring(i))
    }

    init {
        val lines = text.split("\n")
        for (l in lines) {
            val blank = splitLine(l).first
            if (blank.isNotEmpty()) { indent = blank; break }
        }
        if (' ' in indent && '\t' in indent) throw IllegalArgumentException("Mixed tabs and spaces are not allowed")
        nodes.add(Node("", 0, -1))
        var parent = 0
        var prev = 0
        for ((i, l) in lines.withIndex()) {
            val (blank, content) = splitLine(l)
            val cur = blank.length / indent.length
            if (cur * indent.length != blank.length) throw IllegalArgumentException("Invalid indentation on line $i")
            if (cur > prev) parent = i
            else if (cur < prev) parent = nodes.indexOfLast { it.level == cur }
            prev = cur
            nodes.add(Node(content, cur + 1, parent))
        }
    }

    // mode: 0 as given, 1 ascending, 2 descending
    private fun render(n: Int, mode: Int, sb: StringBuilder) {
        sb.append(indent.repeat(nodes[n].level)).append(nodes[n].text).append("\n")
        var kids = nodes.indices.filter { nodes[it].parent == n }
        if (mode == 1) kids = kids.sortedBy { nodes[it].text }
        if (mode == 2) kids = kids.sortedByDescending { nodes[it].text }
        for (k in kids) render(k, mode, sb)
    }

    fun str(mode: Int): String = StringBuilder().also { render(0, mode, it) }.toString()
}

fun main() {
    val spaces = Outline("\nzeta\n    beta\n    gamma\n        lambda\n        kappa\n        mu\n    delta\nalpha\n    theta\n    iota\n    epsilon")
    val tabs = Outline("\nzeta\n\tgamma\n\t\tmu\n\t\tlambda\n\t\tkappa\n\tdelta\n\tbeta\nalpha\n\ttheta\n\tiota\n\tepsilon")
    println("Given the text containing spaces: ${spaces.str(0)}")
    println("The ascending sorted text is: ${spaces.str(1)}")
    println("The descending sorted text is: ${spaces.str(2)}")
    println("Given the text containing tabs: ${tabs.str(0)}")
    println("The ascending sorted text is: ${tabs.str(1)}")
    println("The descending sorted text is: ${tabs.str(2)}")

    println("Trying to parse the first bad outline:")
    try {
        Outline("\nalpha\n    epsilon\n\tiota\n    theta\nzeta\n    beta\n    delta\n    gamma\n    \tkappa\n        lambda\n        mu")
    } catch (e: IllegalArgumentException) { println("Error: ${e.message}") }
    println("Trying to parse the second bad outline:")
    try {
        Outline("\nzeta\n    beta\n   gamma\n        lambda\n         kappa\n        mu\n    delta\nalpha\n    theta\n    iota\n    epsilon")
    } catch (e: IllegalArgumentException) { println("Error: ${e.message}") }
}
