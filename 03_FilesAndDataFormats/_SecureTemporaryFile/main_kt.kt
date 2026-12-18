// Rosetta Code: Secure temporary file - https://rosettacode.org/wiki/Secure_temporary_file
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared output. See ATTRIBUTION.md.
import kotlin.io.path.createTempFile
import kotlin.io.path.deleteExisting
import kotlin.io.path.exists
import kotlin.io.path.readText
import kotlin.io.path.writeText

fun main() {
    val tempFilePath = createTempFile("example", ".tmp")
    println("Temporary file created exclusively - Exists: ${tempFilePath.exists()}")
    tempFilePath.writeText("Hello, temporary file")
    println("Wrote and read back: ${tempFilePath.readText()}")
    tempFilePath.deleteExisting()
    println("Cleanup Check - Exists: ${tempFilePath.exists()}")
}
