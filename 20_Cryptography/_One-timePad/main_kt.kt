// Rosetta Code: One-time pad - https://rosettacode.org/wiki/One-time_pad
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.io.File

const val PAD = "rsc/pad.1tp" // the task's Wikipedia example pad (never changed)
const val COPY = "otp_demo.1tp" // temporary working copy, deleted at the end
const val MESSAGE = "SEND MORE MONEY TO THE OLD MILL AT NOON"

// Keep only the letters A-Z (whitespace and the '-' used mark are ignored).
fun letters(s: String): String = s.uppercase().filter { it in 'A'..'Z' }

// Vigenere-style letter addition (as in the RC solution): sign +1 encrypts, -1 decrypts.
fun shift(text: String, key: String, sign: Int): String {
    val sb = StringBuilder()
    for (i in text.indices) {
        val v = (text[i] - 'A' + sign * (key[i] - 'A') + 26) % 26
        sb.append('A' + v)
    }
    return sb.toString()
}

fun readLines(name: String): MutableList<String> = File(name).readLines().toMutableList()

fun writeLines(name: String, lines: List<String>) = File(name).writeText(lines.joinToString("\n") + "\n")

// Use the next unused pad line: return its index and mark it used with '-'.
fun useKey(lines: MutableList<String>): Int {
    for (i in lines.indices) {
        if (lines[i].startsWith(" ")) {
            lines[i] = "-" + lines[i].substring(1)
            return i
        }
    }
    throw IllegalStateException("pad is all used up")
}

fun main() {
    File(PAD).copyTo(File(COPY), overwrite = true)
    var lines = readLines(COPY)
    val used = lines.count { it.startsWith("-") }
    println("Pad copy $COPY: ${lines.size} lines, $used used")

    val plain = letters(MESSAGE)
    println("Message    : $MESSAGE")
    println("Plaintext  : $plain")

    val idx = useKey(lines)
    var key = letters(lines[idx]).substring(0, plain.length)
    println("Pad line   : ${idx + 1}")
    println("Key letters: $key")
    val cipher = shift(plain, key, 1)
    println("Ciphertext : $cipher")
    writeLines(COPY, lines)

    println("Pad copy after encryption:")
    for (line in readLines(COPY)) println(line.trimEnd())

    // The receiver's side: the same pad line, now marked used, decrypts the message.
    lines = readLines(COPY)
    key = letters(lines[idx]).substring(0, cipher.length)
    println("Decrypted  : ${shift(cipher, key, -1)}")

    File(COPY).delete()
    println("Pad copy deleted.")
}
