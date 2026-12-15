// Rosetta Code: Search in paragraph's text - https://rosettacode.org/wiki/Search_in_paragraph's_text
// Transliterated from main_py.py (Rosetta Code has no Kotlin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import java.io.File

fun main() {
    val rawText = File("rsc/Traceback.txt").readText().replace("\r\n", "\n")
    for (p in rawText.split("\n\n")) {
        if (p.contains("SystemError")) {
            val index = p.indexOf("Traceback (most recent call last):")
            if (index != -1) {
                println(p.substring(index))
                println("----------------")
            }
        }
    }
}
