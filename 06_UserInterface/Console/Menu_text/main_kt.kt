// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed: the Exit item and the outer loop follow main_py.py (same output in every language).
fun menu(list: List<String>): String {
    if (list.isEmpty()) return ""
    val n = list.size
    while (true) {
        println("\n   M E N U\n")
        for (i in 0 until n) println("${i + 1}: ${list[i]}")
        print("\nEnter your choice 1 - $n : ")
        val line = readLine() ?: return "Exit"
        val index = line.toIntOrNull()
        if (index == null || index !in 1..n) continue
        return list[index - 1]
    }
}

fun main(args: Array<String>) {
    val list = listOf(
        "fee fie",
        "huff and puff",
        "mirror mirror",
        "tick tock",
        "Exit"
    )
    while (true) {
        val choice = menu(list)
        if (choice == "Exit") {
            println("\nGoodbye!")
            break
        }
        println("\nYou chose : $choice")
    }
}
