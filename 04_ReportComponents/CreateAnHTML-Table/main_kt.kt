// Rosetta Code: Create an HTML table - https://rosettacode.org/wiki/Create_an_HTML_table
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The random numbers (r.nextInt(10000)) are replaced by one fixed table.
val data = listOf(
    listOf(4821, 7305, 1962), listOf(9140, 2577, 6038), listOf(3316, 8891, 5724),
    listOf(7059, 1483, 9276), listOf(2648, 6512, 3897)
)

fun main(args: Array<String>) {
    val sb = StringBuilder()
    with (sb) {
        append("<table>\n")
        append("<tr><th></th>")
        for (c in 'X'..'Z') append("<th>$c</th>")
        append("</tr>\n")
        val f = "<tr><td style=\"font-weight: bold;\">%d</td><td>%d</td><td>%d</td><td>%d</td></tr>\n"
        for (j in 1..5) {
            append(f.format(j, data[j - 1][0], data[j - 1][1], data[j - 1][2]))
        }
        append("</table>")
    }
    println(sb.toString())
}
