// Rosetta Code: Create a file - https://rosettacode.org/wiki/Create_a_file
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to work in work_kt/ and skip the root (D82); removal retries (Windows can briefly hold a deleted file). See ATTRIBUTION.md.
import java.io.File

// Windows can briefly hold a deleted file, so removal retries.
fun removeWork(work: File) {
    for (i in 0 until 50) {
        work.deleteRecursively()
        if (!work.exists()) return
        Thread.sleep(20)
    }
}

fun main() {
    val work = File("work_kt")
    removeWork(work)
    work.mkdir()
    val filePaths = arrayOf("output.txt")
    val dirPaths  = arrayOf("docs")
    var f: File
    for (path in dirPaths) {
        f = File(work, path)
        if (f.mkdir())
            println("$path successfully created")
        else
            println("$path already exists")
    }
    for (path in filePaths) {
        f = File(work, path)
        if (f.createNewFile())
            println("$path successfully created")
        else
            println("$path already exists")
    }
    println("Filesystem root skipped (D82): creating files there needs administrator rights")
    removeWork(work)
}
