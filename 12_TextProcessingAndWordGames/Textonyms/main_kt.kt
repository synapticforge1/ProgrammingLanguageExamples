// Rosetta Code: Textonyms - https://rosettacode.org/wiki/Textonyms
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.io.File

val wordList = "rsc/unixdict.txt"
const val DIGITS = "22233344455566677778889999"
val map = mutableMapOf<String, MutableList<String>>()

fun processList() {
    var countValid = 0
    var countAll = 0
    val f = File(wordList)
    val sb = StringBuilder()
    f.forEachLine { line ->
        for (word in line.trim().split(Regex("\\s+")).filter { it.isNotEmpty() }) {
            countAll++
            var valid = true
            sb.setLength(0)
            for (c in word.lowercase()) {
                if (c !in 'a'..'z') {
                    valid = false
                    break
                }
                sb.append(DIGITS[c - 'a'])
            }
            if (valid) {
                countValid++
                val key = sb.toString()
                if (map.containsKey(key)) {
                    map[key]!!.add(word.lowercase())
                }
                else {
                    map.put(key, mutableListOf(word.lowercase()))
                }
            }
        }
    }
    val textonyms = map.filter { it.value.size > 1 }.toList()
    println("Read $countAll words from '$wordList'")
    val report = "\nThere are $countValid words in $wordList " +
                 "which can be represented by the Textonyms mapping.\n" +
                 "They require ${map.size} digit combinations to represent them.\n" +
                 "${textonyms.size} digit combinations represent Textonyms."
    println(report)
    val most = map.values.maxOf { it.size }
    println("\nThe numbers mapping to the most words map to $most words each:")
    for (k in map.filter { it.value.size == most }.keys.sorted())
        println("  $k maps to: ${map[k]!!.joinToString(", ")}")
}

// fixed moves instead of reading the keyboard, so the output is deterministic
fun interactiveConversions() {
    for (move in listOf("269", "paw", "home", "12", "9999999999", "")) {
        println("\nType a number or a word to get the translation and textonyms: $move")
        val inp = move.trim().lowercase()
        if (inp.isEmpty()) {
            println("Thank you")
            break
        }
        if (inp.all { it in '2'..'9' }) {
            val w = map[inp]
            if (w != null) println("  Number $inp has the following textonyms in the dictionary: ${w.joinToString(", ")}")
            else println("  Number $inp has no textonyms in the dictionary.")
        }
        else if (inp.all { it in 'a'..'z' }) {
            val num = inp.map { DIGITS[it - 'a'] }.joinToString("")
            val w = map[num] ?: mutableListOf()
            println("  Word $inp is${if (inp in w) "" else "n't"} in the dictionary and is number $num with textonyms: ${w.joinToString(", ")}")
        }
        else println("  I don't understand '$inp'")
    }
}

fun main() {
    processList()
    interactiveConversions()
}
