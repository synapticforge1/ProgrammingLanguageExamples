// Rosetta Code: Base64 encode data - https://rosettacode.org/wiki/Base64_encode_data
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data (rsc/favicon.ico is the saved copy in this folder). See ATTRIBUTION.md.
import java.io.File
import java.util.Base64

fun main(args: Array<String>) {
    val path = "rsc/favicon.ico" // already downloaded to current directory
    val bytes = File(path).readBytes()
    val base64 = Base64.getEncoder().encodeToString(bytes)
    println(base64)
}
