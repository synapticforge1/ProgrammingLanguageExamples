// Rosetta Code: Selectively replace multiple instances of a character within a string - https://rosettacode.org/wiki/Selectively_replace_multiple_instances_of_a_character_within_a_string
// Transliterated from main_py.py (Rosetta Code has no Kotlin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
fun trString(oldString: String, repDict: Map<Char, Map<Int, Char>>): String {
    val seen = mutableMapOf<Char, Int>()
    val newChars = StringBuilder()
    for (c in oldString) {
        val i = (seen[c] ?: 0) + 1
        seen[c] = i
        newChars.append(repDict[c]?.get(i) ?: c)
    }
    return newChars.toString()
}

fun main() {
    val rep = mapOf(
        'a' to mapOf(1 to 'A', 2 to 'B', 4 to 'C', 5 to 'D'),
        'b' to mapOf(1 to 'E'),
        'r' to mapOf(2 to 'F')
    )
    println("abracadabra -> " + trString("abracadabra", rep))
}
