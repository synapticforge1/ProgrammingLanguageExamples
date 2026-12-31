// Rosetta Code: Anagrams/Deranged anagrams - https://rosettacode.org/wiki/Anagrams/Deranged_anagrams
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), reading rsc/unixdict.txt from the folder instead of the web. See ATTRIBUTION.md.
import java.io.File

fun isDeranged(s1: String, s2: String): Boolean {
    return (0 until s1.length).none { s1[it] == s2[it] }
}

fun main(args: Array<String>) {
    val anagrams = mutableMapOf<String, MutableList<String>>()
    var count = 0
    for (word in File("rsc/unixdict.txt").readLines()) {
        val chars = word.toCharArray()
        chars.sort()
        val key = chars.joinToString("")
        if (!anagrams.containsKey(key)) {
            anagrams.put(key, mutableListOf<String>())
            anagrams[key]!!.add(word)
        }
        else {
            val deranged = anagrams[key]!!.any { isDeranged(it, word) }
            if (deranged) {
                anagrams[key]!!.add(word)
                count = Math.max(count, word.length)
            }
        }
    }
    anagrams.values
        .filter { it.size > 1 && it[0].length == count }
        .forEach { println(it.joinToString(" ")) }
}
