// Rosetta Code: Truncate a file - https://rosettacode.org/wiki/Truncate_a_file
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.io.File
import java.io.FileOutputStream
import java.nio.channels.FileChannel

fun truncateFile(fileName: String, newSize: Long) {
    // FileOutputStream would create a missing file, so check first
    if (!File(fileName).isFile) {
        println("File not found")
        return
    }
    var fc: FileChannel? = null
    try {
        fc = FileOutputStream(fileName, true).channel
        if (newSize >= fc.size())
            println("Requested file size isn't less than existing size")
        else {
            fc.truncate(newSize)
            println("Truncated test.txt to $newSize bytes")
        }
    }
    catch (ex: Exception) {
        println(ex.message)
    }
    finally {
        fc!!.close()
    }
}

// retries removal (Windows can briefly hold a deleted file)
fun removeWork(work: File) {
    repeat(50) {
        work.deleteRecursively()
        if (!work.exists()) return
        Thread.sleep(20)
    }
    check(work.deleteRecursively()) { "cannot remove work_kt" }
}

fun main() {
    val work = File("work_kt")
    removeWork(work)
    work.mkdirs()
    val file = File(work, "test.txt")
    File("rsc/test.txt").copyTo(file)
    println("before: test.txt has ${file.length()} bytes")
    truncateFile(file.path, 10)
    println("after: test.txt has ${file.length()} bytes: ${file.readText()}")
    truncateFile(file.path, 10)
    truncateFile(File(work, "missing.txt").path, 5)
    removeWork(work)
}
