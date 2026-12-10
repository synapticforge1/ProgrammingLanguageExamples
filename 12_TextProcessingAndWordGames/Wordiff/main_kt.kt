// Rosetta Code: Wordiff - https://rosettacode.org/wiki/Wordiff
// Transliterated from main_py.py (Rosetta Code has no Kotlin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import java.io.File

// Interactive game, run with a fixed script so the output is the same every time: the players'
// line and the moves come from SCRIPTED_INPUT instead of the keyboard, and the start word is fixed.
const val START_WORD = "boat"
val SCRIPTED_INPUT = listOf("alice bob", "coat", "cat", "cart", "dart", "dirt", "dirty", "dusty")
var scriptPos = 0

// Stand-in for readLine(): print the prompt and the next scripted line, as a terminal would show them.
fun readScripted(prompt: String): String {
    val line = SCRIPTED_INPUT[scriptPos++]
    println(prompt + line)
    return line
}

val wordRegexp = Regex("^[a-z]{3,}$")

fun loadDictionary(fname: String): Set<String> {
    val f = File(fname)
    if (!f.exists()) {
        println("File not found: $fname")
        return emptySet()
    }
    return f.readLines().map { it.trim().lowercase() }.filter { wordRegexp.matches(it) }.toSet()
}

fun getPlayers(): List<String> {
    val names = readScripted("Space separated list of contestants (leave empty for single player): ").trim()
    if (names.isEmpty()) return listOf("User")
    return names.split(Regex("\\s+")).map { it.lowercase().replaceFirstChar { c -> c.uppercase() } }
}

fun isWordiff(wordiffs: List<String>, word: String, dic: Set<String>, comment: Boolean = true): Boolean {
    if (word !in dic) {
        if (comment) println("That word is not in my dictionary")
        return false
    }
    if (word in wordiffs) {
        if (comment) println("That word was already used.")
        return false
    }
    val prev = wordiffs.last()
    if (word.length < prev.length) return isWordiffRemoval(word, prev, comment)
    if (word.length > prev.length) return isWordiffInsertion(word, prev, comment)
    return isWordiffChange(word, prev, comment)
}

fun isWordiffRemoval(word: String, prev: String, comment: Boolean): Boolean {
    val ans = prev.indices.any { prev.substring(0, it) + prev.substring(it + 1) == word }
    if (!ans && comment) println("Word is not derived by removal of one letter.")
    return ans
}

fun isWordiffInsertion(word: String, prev: String, comment: Boolean): Boolean {
    val diff = IntArray(26)
    for (c in word) diff[c - 'a']++
    for (c in prev) diff[c - 'a']--
    val extra = diff.filter { it > 0 }.sum()
    if (extra != 1) {
        if (comment) println("More than one character insertion difference.")
        return false
    }
    val ans = word.indices.any { word.substring(0, it) + word.substring(it + 1) == prev }
    if (!ans && comment) println("Word is not derived by insertion of one letter.")
    return ans
}

fun isWordiffChange(word: String, prev: String, comment: Boolean): Boolean {
    val diffcount = word.indices.count { word[it] != prev[it] }
    if (diffcount != 1) {
        if (comment) println("More or less than exactly one character changed.")
        return false
    }
    return true
}

// Valid alternative words, in alphabetical order, at most `limit` of them.
fun couldHaveGot(wordiffs: List<String>, dic: Set<String>, limit: Int = 10): List<String> =
    dic.filter { it !in wordiffs && isWordiff(wordiffs, it, dic, false) }.sorted().take(limit)

fun main() {
    println("--- WELCOME TO WORDIFF ---")
    println("HOW TO PLAY: Enter a word that changes, adds, or removes exactly ONE letter.")
    println("Example: CAT -> COAT -> BOAT -> BOT")
    println("-".repeat(26))

    println("Initializing dictionary...")
    val dic = loadDictionary("rsc/words.txt")
    if (dic.isEmpty()) {
        println("Dictionary could not be loaded. Please ensure 'rsc/words.txt' exists.")
        return
    }

    // The start word must be three or four letters long
    check(START_WORD in dic && (START_WORD.length == 3 || START_WORD.length == 4))
    val wordiffs = mutableListOf(START_WORD)

    val players = getPlayers()
    println("\nStarting word: $START_WORD")

    var turn = 0
    while (true) {
        val name = players[turn % players.size]
        turn++
        val word = readScripted("$name (${wordiffs.last()}): ").trim().lowercase()
        if (isWordiff(wordiffs, word, dic)) {
            wordiffs.add(word)
        } else {
            println("\nGAME OVER $name!")
            val suggestions = couldHaveGot(wordiffs, dic)
            if (suggestions.isNotEmpty()) {
                println("You could have used: " + suggestions.joinToString(", "))
            }
            break
        }
    }
}
