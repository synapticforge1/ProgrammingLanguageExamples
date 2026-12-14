// Original example from this collection (not a Rosetta Code task): SHA1Vault
// Transliterated from main_py.py.
import java.security.MessageDigest

// XOR each byte of data with the SHA-1 of the key, repeating the 20-byte mask.
fun sha1Xor(data: ByteArray, key: String): ByteArray {
    val mask = MessageDigest.getInstance("SHA-1").digest(key.toByteArray(Charsets.UTF_8))
    return ByteArray(data.size) { i -> (data[i].toInt() xor mask[i % mask.size].toInt()).toByte() }
}

fun main() {
    val text = "Default Secret Message"
    val key = "standard-key"
    val enc = sha1Xor(text.toByteArray(Charsets.UTF_8), key)
    val dec = sha1Xor(enc, key)
    println("Message:   $text")
    println("Encrypted: " + enc.joinToString("") { "%02x".format(it.toInt() and 0xff) })
    println("Decrypted: " + String(dec, Charsets.UTF_8))
}
