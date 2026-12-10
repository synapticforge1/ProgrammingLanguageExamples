// Rosetta Code: MD5 - https://rosettacode.org/wiki/MD5
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.security.MessageDigest

fun main() {
    val text  = "Hello, World!"
    val bytes = text.toByteArray()
    val md = MessageDigest.getInstance("MD5")
    val digest = md.digest(bytes)
    println("Original Text: $text")
    print("MD5 Hash:      ")
    for (byte in digest) print("%02x".format(byte))
    println()
}
