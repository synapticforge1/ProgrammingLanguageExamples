import kotlin.math.ceil
import kotlin.math.sqrt

typealias Square = Array<Array<String>>
fun <T> group(it: Iterable<T>, n: Int): Sequence<List<T?>> {
    return it.chunked(n) { chunk -> chunk + List(n - chunk.size) { null } }.asSequence()
}

fun polybiusSquare(alphabet: String): Square {
    val size = ceil(sqrt(alphabet.length.toDouble())).toInt()
    return group(alphabet.asIterable(), size).map { it.toTypedArray() }.toList().toTypedArray()
}

fun polybiusMap(square: Square): Map<String, Pair<Int, Int>> {
    return square.flatMapIndexed { i, row ->
        row.mapIndexed { j, char ->
            char to Pair(i + 1, j + 1)
        }
    }.toMap()
}

fun encrypt(message: String, square: Square): String {
    val map = polybiusMap(square)
    return group(message.flatMap { map[it.toString()] ?: emptyList() }, 2)
        .joinToString("") { (x, y) -> square[x!! - 1][y!! - 1] }
}

fun decrypt(message: String, square: Square): String {
    val map = polybiusMap(square)
    val size = square.size
    return group(message.asIterable(), size)
        .flatMap { it.filterNotNull() }
        .chunked(2)
        .joinToString("") { (x, y) -> square[x - 1][y - 1] }
}

fun normalize(message: String): String {
    return message.uppercase().replace("J", "I")
}

fun main() {
    val typicalPolybiusSquare = polybiusSquare(
        alphabet = ('A'..'Z').filterNot { it == 'J' }.joinToString("")
    )
    val examplePolybiusSquare = polybiusSquare(
        alphabet = "BGWKZQPNDSIOAXEFCLUMTHYVR"
    )
    val testCases = listOf(
        Pair("ATTACKATDAWN", typicalPolybiusSquare),
        Pair("FLEEATONCE", examplePolybiusSquare),
        Pair("FLEEATONCE", typicalPolybiusSquare),
        Pair(
            normalize("The invasion will start on the first of January"),
            polybiusSquare(alphabet = "PLAYFIREXMBCDGHKNOQSTUVWZ")
        ),
        Pair(
            "The invasion will start on the first of January".uppercase(),
            polybiusSquare(alphabet = ('A'..'Z').plus('0'..'9').joinToString(""))
        )
    )
    testCases.forEach { (message, square) ->
        println(square.contentDeepToString())
        println("Message  : $message")
        println("Encrypted: ${encrypt(message, square)}")
        println("Decrypted: ${decrypt(encrypt(message, square), square)}")
        println("")
    }
}


