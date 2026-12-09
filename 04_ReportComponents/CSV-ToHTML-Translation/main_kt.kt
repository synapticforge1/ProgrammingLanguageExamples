// Rosetta Code: CSV to HTML translation - https://rosettacode.org/wiki/CSV_to_HTML_translation
// Adapted from the Rosetta Code Kotlin solution (GFDL 1.3), updated for the shared test data (header row in THEAD, indented output, no &apos; escape). See ATTRIBUTION.md.
val csv =
    "Character,Speech\n" +
    "The multitude,The messiah! Show us the messiah!\n" +
    "Brians mother,<angry>Now you listen here! He's not the messiah; " +
    "he's a very naughty boy! Now go away!</angry>\n" +
    "The multitude,Who are you?\n" +
    "Brians mother,I'm his mother; that's who!\n" +
    "The multitude,Behold his mother! Behold his mother!"

fun main() {
    val i = "  "  // indent
    val sb = StringBuilder("<TABLE border=\"1\" summary=\"csv2html extra program output\">\n$i<THEAD bgcolor=\"yellow\">\n")
    for ((n, line) in csv.split('\n').withIndex()) {
        val tag = if (n == 0) "TH" else "TD"
        if (n == 1) sb.append("$i</THEAD>\n$i<TBODY bgcolor=\"orange\">\n")
        sb.append("$i$i<TR>\n")
        for (cell in line.split(',')) {
            sb.append("$i$i$i<$tag>")
            for (c in cell) {
                sb.append(when (c) {
                    '&' -> "&amp;"
                    '<' -> "&lt;"
                    '>' -> "&gt;"
                    else -> c.toString()
                })
            }
            sb.append("</$tag>\n")
        }
        sb.append("$i$i</TR>\n")
    }
    sb.append("$i</TBODY>\n</TABLE>")
    println(sb.toString())
}
