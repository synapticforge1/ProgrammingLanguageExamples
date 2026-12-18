// Rosetta Code: Write entire file - https://rosettacode.org/wiki/Write_entire_file
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed (D82): works in a fresh work_kt/ folder and removes it at the end, so the example folder stays unchanged. Retries removal (Windows can briefly hold a deleted file).
// version 1.1.2

import java.io.File

// Remove the work folder, retrying while it still exists (Windows can briefly hold a deleted file).
fun removeWork(dir: File) {
    for (i in 0 until 50) {
        dir.deleteRecursively()
        if (!dir.exists()) return
        Thread.sleep(20)
    }
    throw java.io.IOException("cannot remove $dir")
}

fun main(args: Array<String>) {
    val dir = File("work_kt")
    removeWork(dir)
    dir.mkdirs()
    val file = File("work_kt/filename.txt")

    var text = "Old content, longer than the new text."
    file.writeText(text)
    println("wrote filename.txt (${file.length()} bytes)")

    text = "Sample text."
    file.writeText(text)
    println("overwrote filename.txt (${file.length()} bytes)")

    println("read back: ${file.readText()}")
    removeWork(dir)
}
