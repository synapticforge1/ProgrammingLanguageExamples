// Rosetta Code: Word ladder - https://rosettacode.org/wiki/Word_ladder
// Transliterated from main_cpp.cpp (Rosetta Code has no Kotlin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import java.io.File

// Returns true if strings s1 and s2 differ by one character.
fun oneAway(s1: String, s2: String): Boolean {
    if (s1.length != s2.length) return false
    var diff = 0
    for (i in s1.indices) {
        if (s1[i] != s2[i]) {
            diff++
            if (diff > 1) return false
        }
    }
    return diff == 1
}

// Breadth-first search over the words of the same length, neighbours in word-list order.
fun wordLadder(words: List<String>, from: String, to: String) {
    var poss = words.filter { it.length == from.length }
    val queue = ArrayList<List<String>>()
    queue.add(listOf(from))
    var head = 0
    while (head < queue.size) {
        val curr = queue[head++]
        val last = curr.last()
        val next = poss.filter { oneAway(it, last) }
        if (to in next) {
            println((curr + to).joinToString(" -> "))
            return
        }
        poss = poss.filter { !oneAway(it, last) }
        for (w in next) queue.add(curr + w)
    }
    println("$from can not be turned into $to")
}

fun main() {
    val words = File("rsc/unixdict.txt").readLines().map { it.trim().lowercase() }.filter { it.isNotEmpty() }
    for ((a, b) in listOf("boy" to "man", "girl" to "lady", "john" to "jane", "alien" to "drool", "child" to "adult")) {
        wordLadder(words, a, b)
    }
}
