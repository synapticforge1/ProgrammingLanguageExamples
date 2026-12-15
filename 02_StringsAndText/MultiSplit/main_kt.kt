// Rosetta Code: Multisplit - https://rosettacode.org/wiki/Multisplit
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fun multisplit(input: String, delimiters: Array<String>): String {
    val parts = mutableListOf<String>()
    var index = 0
    var last = 0
    while (index < input.length) {
        var matched = false
        for ((j, d) in delimiters.withIndex()) {
            if (input.drop(index).take(d.length) == d) {
                if (index > last) parts.add("'" + input.substring(last, index) + "'")
                parts.add("($j, $index)")
                index += d.length
                last = index
                matched = true
                break
            }
        }
        if (!matched) index++
    }
    if (index > last) parts.add("'" + input.substring(last, index) + "'")
    return parts.joinToString(", ", "[", "]")
}

fun main() {
    val input = "a!===b=!=c"
    println(multisplit(input, arrayOf("==", "!=", "=")))
    println(multisplit(input, arrayOf("!=", "==", "=")))
}
