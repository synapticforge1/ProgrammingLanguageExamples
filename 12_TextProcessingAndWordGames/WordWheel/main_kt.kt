// Rosetta Code: Word wheel - https://rosettacode.org/wiki/Word_wheel
// Transliterated from main_java.java (Rosetta Code has no Kotlin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import java.io.File

fun main() {
    val wordWheel = "NDEOKGELW"
    val allLetters = wordWheel.lowercase()
    val middle = allLetters[4]
    val words = File("rsc/unixdict.txt").readLines()

    val found = words.filter { word ->
        if (word.length !in 3..9 || middle !in word) return@filter false
        // Each letter may be used only as many times as it appears in the wheel.
        val letters = StringBuilder(allLetters)
        for (ch in word) {
            val index = letters.indexOf(ch.toString())
            if (index == -1) return@filter false
            letters.deleteCharAt(index)
        }
        true
    }
    println("Found ${found.size} words:")
    found.forEach { println(it) }
}
