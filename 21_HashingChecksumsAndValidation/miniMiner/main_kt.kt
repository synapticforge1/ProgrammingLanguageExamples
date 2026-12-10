// Original example from this collection (not a Rosetta Code task): miniMiner
// Transliterated from main_py.py.
import java.security.MessageDigest

fun mine(text: String, difficulty: String, startNonce: Long, stepBy: Long, limit: Long): Long? {
    val sha = MessageDigest.getInstance("SHA-256")
    var nonce = startNonce
    while (nonce < limit) {
        // Create the input string: "Rosetta code" + nonce
        val input = "$text$nonce"

        // Double SHA-256: the second hash is of the raw bytes of the first
        val firstPass = sha.digest(input.toByteArray(Charsets.UTF_8))
        val finalHash = sha.digest(firstPass).joinToString("") { "%02x".format(it) }

        if (finalHash.startsWith(difficulty)) {
            return nonce
        }

        nonce += stepBy
    }
    return null
}

fun main() {
    val text = "Rosetta code"
    val difficulty = "000000"
    val rangeLimit = 13000000L

    // PASS 1: EVEN
    println("Starting PASS 1: Even numbers only...")
    var result = mine(text, difficulty, 0, 2, rangeLimit)
    if (result != null) {
        println("Success! Found in Even Pass. Nonce: $result")
        return
    }

    // PASS 2: ODD
    println("Even Pass failed. Starting PASS 2: Odd numbers only...")
    result = mine(text, difficulty, 1, 2, rangeLimit)
    if (result != null) {
        println("Success! Found in Odd Pass. Nonce: $result")
        return
    }

    println("No hash found within the range 0-$rangeLimit")
}
