// Rosetta Code: Word wrap - https://rosettacode.org/wiki/Word_wrap
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data (words are split on single spaces, so the double space after a period is kept, as in Python's textwrap). See ATTRIBUTION.md.
val text =
    "Reformat the single paragraph in 'text' to fit in lines of no more than 'width' columns, " +
    "and return a new string containing the entire wrapped paragraph.  As with wrap(), tabs are " +
    "expanded and other whitespace characters converted to space.  See TextWrapper class for " +
    "available keyword args to customize wrapping behaviour."

fun greedyWordwrap(text: String, lineWidth: Int): String {
    val words = text.split(' ')
    val sb = StringBuilder(words[0])
    var spaceLeft = lineWidth - words[0].length
    for (word in words.drop(1)) {
        val len = word.length
        if (len + 1 > spaceLeft) {
            sb.append("\n").append(word)
            spaceLeft = lineWidth - len
        }
        else {
            sb.append(" ").append(word)
            spaceLeft -= (len + 1)
        }
    }
    return sb.toString()
}

fun main() {
    println(greedyWordwrap(text, 75))
    println()
    println(greedyWordwrap(text, 45))
    println()
    println(greedyWordwrap(text, 85))
}
