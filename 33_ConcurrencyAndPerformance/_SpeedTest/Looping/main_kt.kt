// Original benchmark from this collection (not a Rosetta Code task): Looping
// Transliterated from main_py.py.
fun runner(): String {
    // A pre-sized StringBuilder avoids repeated concatenation.
    val sb = StringBuilder(8_000_000)
    for (i in 1..1_000_000) {
        sb.append(i).append(' ')
    }
    return sb.toString()
}

fun main() {
    val start = System.nanoTime()
    val output = runner()
    val end = System.nanoTime()

    // The string itself is not printed (about 6.9 MB); a summary read back from it is.
    println("Built a string of ${output.count { it == ' ' }} numbers: ${output.length} characters")
    val last = output.lastIndexOf(' ', output.length - 2) + 1
    println("Last number: ${output.substring(last, output.length - 1)}")

    System.err.println("${(end - start) / 1e6} milli-s")
}
