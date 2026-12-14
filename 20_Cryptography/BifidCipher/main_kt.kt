// Rosetta Code: Bifid cipher - https://rosettacode.org/wiki/Bifid_cipher
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import kotlin.math.sqrt

data class Square(private val square: String) {
    val dim: Int =
        Math.ceil(sqrt(square.length.toDouble())).toInt()
    fun contains(ch: Char): Boolean = square.indexOf(ch) >= 0
    fun encode(ch: Char): Pair<Int, Int> =
        square.indexOf(ch).let { idx -> Pair(idx / dim, idx.mod(dim)) }
    fun decode(pair: List<Int>): Char =
        square[pair[0] * dim + pair[1]]
    fun decode(row: Int, col: Int): Char =
        square[row * dim + col]
    // Prints the square the way Python's pprint prints a tuple of tuples.
    fun display() {
        for (r in 0 until dim) {
            val cells = (0 until dim).joinToString(", ") { c -> "'" + square[r * dim + c] + "'" }
            println((if (r == 0) "((" else " (") + cells + (if (r == dim - 1) "))" else "),"))
        }
    }
}

class Bifid(private val square: Square) {
    // Characters that are not in the square (spaces) are ignored.
    fun encrypt(text: String): String {
        val str = text.filter { square.contains(it) }
        fun expandAndScatter(str: String): IntArray {
            val buffer = IntArray(str.length * 2)
            str.forEachIndexed { i, ch ->
                with(square.encode(ch)) {
                    buffer[i] = first
                    buffer[str.length + i] = second
                }
            }
            return buffer
        }
        val buffer = expandAndScatter(str)
        val characters: List<Char> = buffer.asIterable()
            .windowed(size = 2, step = 2)
            .map { square.decode(it) }
        return String(characters.toCharArray())
    }

    fun decrypt(text: String): String {
        val str = text.filter { square.contains(it) }
        fun expand(str: String): IntArray {
            val buffer = IntArray(str.length * 2)
            for (i in buffer.indices step 2) {
                with(square.encode(str[i / 2])) {
                    buffer[i] = first
                    buffer[1 + i] = second
                }
            }
            return buffer
        }
        val buffer = expand(str)
        val characters = str.toCharArray()
        for (i in characters.indices) {
            characters[i] = square.decode(buffer[i], buffer[characters.size + i])
        }
        return String(characters)
    }
}

fun runTest(alphabet: String, message: String) {
    val square = Square(alphabet)
    val bifid = Bifid(square)
    square.display()
    println("Message  : $message")
    val encrypted = bifid.encrypt(message)
    println("Encrypted: $encrypted")
    println("Decrypted: ${bifid.decrypt(encrypted)}")
    println()
}

fun main() {
    System.setOut(java.io.PrintStream(System.out, true, "UTF-8"))
    val text = "The invasion will start on the first of January"
    runTest("ABCDEFGHIKLMNOPQRSTUVWXYZ", "ATTACKATDAWN")
    runTest("BGWKZQPNDSIOAXEFCLUMTHYVR", "FLEEATONCE")
    runTest("ABCDEFGHIKLMNOPQRSTUVWXYZ", "FLEEATONCE")
    runTest("PLAYFIREXMBCDGHKNOQSTUVWZ", text.uppercase().replace('J', 'I'))
    runTest("ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789", text.uppercase())
}
