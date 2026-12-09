fun main() {
    val aVec = listOf(1, 2, 3, 4, 5)
    val bVec = List(5) { 6 }
    val cVec = concatenateArrays(aVec, bVec)
    println("$aVec ~ $bVec => $cVec")
}

fun <T> concatenateArrays(x: List<T>, y: List<T>): List<T> {
    return x + y
}


