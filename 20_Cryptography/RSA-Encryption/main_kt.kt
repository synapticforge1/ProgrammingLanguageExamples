// Rosetta Code: RSA code - https://rosettacode.org/wiki/RSA_code
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.math.BigInteger

fun show(label: String, value: Any) = println(label.padEnd(24) + " " + value)

fun main() {
    val n = BigInteger("9516311845790656153499716760847001433441357")
    val e = BigInteger("65537")
    val d = BigInteger("5617843187844953170308463622230283376298685")
    val c = Charsets.UTF_8
    val plainText = "Rosetta Code!"
    show("message", plainText)
    val bytes = plainText.toByteArray(c)
    show("hex data", "b'" + bytes.joinToString("") { "%02x".format(it) } + "'")
    val plainNum = BigInteger(bytes)
    show("plain text integer", plainNum)
    if (plainNum > n) {
        println("Plaintext is too long")
        return
    }

    val enc = plainNum.modPow(e, n)
    show("encrypted text integer", enc)

    val dec = enc.modPow(d, n)
    show("decrypted text integer", dec)

    val decText = dec.toByteArray().toString(c)
    show("message", decText)
}
