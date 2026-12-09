import java.util.HashMap

fun main() {
    val olympicMedals = HashMap<String, Triple<Int, Int, Int>>()
    olympicMedals["United States"] = Triple(1072, 859, 749)
    olympicMedals["Soviet Union"] = Triple(473, 376, 355)
    olympicMedals["Great Britain"] = Triple(246, 276, 284)
    olympicMedals["Germany"] = Triple(252, 260, 270)
    for ((country, medals) in olympicMedals) {
        println("${country} has had ${medals.first} gold medals, ${medals.second} silver medals, and ${medals.third} bronze medals")
    }
}


