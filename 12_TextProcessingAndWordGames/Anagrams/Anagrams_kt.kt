import java.net.URL

fun main() {
    val url = URL("http://wiki.puzzlers.org/pub/wordlists/unixdict.txt")
    val words = url.readText().split("\n")
    val anagram = mutableMapOf<List<Char>, MutableList<String>>()
    
    for (word in words) {
        val sortedWord = word.toCharArray().sorted()
        anagram.getOrPut(sortedWord) { mutableListOf() }.add(word)
    }
    
    val count = anagram.values.map { it.size }.maxOrNull() ?: 0
    for (ana in anagram.values) {
        if (ana.size >= count) {
            println(ana)
        }
    }
}