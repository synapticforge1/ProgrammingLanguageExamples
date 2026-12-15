// Rosetta Code: Strip comments from a string - https://rosettacode.org/wiki/Strip_comments_from_a_string
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data (its regex matched // and /* */ comments; it now matches the task's markers). See ATTRIBUTION.md.
fun stripComments(s: String, sep: String): String {
    val r = Regex("[" + sep + "].*$")
    return s.replace(r, "").trim()
}

fun main() {
    val s = "apples ; pears # and bananas"
    println(stripComments(s, ";#"))
    println(stripComments(s, "!"))
}
