// Original example from this collection (not a Rosetta Code task): TranspositionCipher
// Transliterated from main_py.py.
fun encryptTransposition(key: Int, message: String): String {
    val clean = message.replace(" ", "")
    val rows = (clean.length + key - 1) / key
    val padded = clean.padEnd(rows * key, 'X')
    val sb = StringBuilder()
    for (col in 0 until key) {
        for (row in 0 until rows) {
            sb.append(padded[col + row * key])
        }
    }
    return sb.toString()
}

fun decryptTransposition(key: Int, ciphertext: String): String {
    val rows = (ciphertext.length + key - 1) / key
    val grid = CharArray(ciphertext.length) { ' ' }
    var idx = 0
    for (col in 0 until key) {
        for (row in 0 until rows) {
            val index = col + row * key
            if (idx < ciphertext.length) {
                grid[index] = ciphertext[idx]
                idx++
            }
        }
    }
    return String(grid)
}

fun main() {
    val key = 4
    val original = "MEETMEATTHEPARK"
    val encrypted = encryptTransposition(key, original)
    val decrypted = decryptTransposition(key, encrypted)
    println("Key:       $key")
    println("Original:  $original")
    println("Encrypted: $encrypted")
    println("Decrypted: $decrypted")
}
