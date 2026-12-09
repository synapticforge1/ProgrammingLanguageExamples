// Rosetta Code: Ranking methods - https://rosettacode.org/wiki/Ranking_methods
// Adapted from the Rosetta Code Kotlin solution (GFDL 1.3), updated for Kotlin 2.x (main without args). See ATTRIBUTION.md.
/* all ranking functions assume the array of Pairs is non-empty and already sorted by decreasing order of scores
   and then, if the scores are equal, by reverse alphabetic order of names
*/

fun standardRanking(scores: Array<Pair<Int, String>>): IntArray {   
    val rankings = IntArray(scores.size)
    rankings[0] = 1
    for (i in 1 until scores.size) rankings[i] = if (scores[i].first == scores[i - 1].first) rankings[i - 1] else i + 1
    return rankings
}

fun modifiedRanking(scores: Array<Pair<Int, String>>): IntArray {   
    val rankings = IntArray(scores.size)
    rankings[0] = 1 
    for (i in 1 until scores.size) {
        rankings[i] = i + 1 
        val currScore = scores[i].first         
        for (j in i - 1 downTo 0) {
            if (currScore != scores[j].first) break
            rankings[j] = i + 1
        }       
    }
    return rankings
}

fun denseRanking(scores: Array<Pair<Int, String>>): IntArray {   
    val rankings = IntArray(scores.size)
    rankings[0] = 1
    var prevRanking = 1
    for (i in 1 until scores.size) rankings[i] = if (scores[i].first == scores[i - 1].first) prevRanking else ++prevRanking
    return rankings
}

fun ordinalRanking(scores: Array<Pair<Int, String>>) = IntArray(scores.size) { it + 1 }  

fun fractionalRanking(scores: Array<Pair<Int, String>>): DoubleArray {
    val rankings = DoubleArray(scores.size)
    rankings[0] = 1.0 
    for (i in 1 until scores.size) {
        var k = i 
        val currScore = scores[i].first         
        for (j in i - 1 downTo 0) {
            if (currScore != scores[j].first) break
            k = j
        }
        val avg = (k..i).average() + 1.0
        for (m in k..i) rankings[m] = avg       
    }
    return rankings
}    

fun printRankings(title: String, rankings: IntArray, scores: Array<Pair<Int, String>>) {
    println("\n$title:")
    for (i in 0 until rankings.size) { 
        println("  ${"%3d".format(rankings[i])}, [${scores[i].first}, '${scores[i].second}']")
    }
}

fun printFractionalRankings(title: String, rankings: DoubleArray, scores: Array<Pair<Int, String>>) {
    println("\n$title:")
    for (i in 0 until rankings.size) { 
        println("  ${"%3.1f".format(java.util.Locale.ROOT, rankings[i])}, [${scores[i].first}, '${scores[i].second}']")
    }
}

fun main() {
    val scores = arrayOf(44 to "Solomon",  42 to "Jason", 42 to "Errol",  41 to "Garry",
                         41 to "Bernard",  41 to "Barry", 39 to "Stephen")
    println("\nScores to be ranked (best first):")
    for ((s, name) in scores) println("        $s $name")
    printRankings("scRank", standardRanking(scores), scores)
    printRankings("mcRank", modifiedRanking(scores), scores)
    printRankings("dRank", denseRanking(scores), scores)
    printRankings("oRank", ordinalRanking(scores), scores)
    printFractionalRankings("fRank", fractionalRanking(scores), scores)
}
