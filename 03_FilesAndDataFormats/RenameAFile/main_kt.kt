// Rosetta Code: Rename a file - https://rosettacode.org/wiki/Rename_a_file
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed (D82): works in a fresh work_kt/ copy of docs/ (removed at the end) so the folder stays unchanged, and skips the filesystem root (needs administrator rights). Windows can briefly lock a just-written directory, so its rename is retried. Removal of the work folder is retried too (Windows can briefly hold a deleted file).
import java.io.File

// Remove the work folder, retrying while it is still there (Windows can briefly hold a deleted file).
fun removeWork(work: File) {
    for (attempt in 0 until 50) {
        work.deleteRecursively()
        if (!work.exists()) return
        Thread.sleep(20)
    }
    throw java.io.IOException("cannot remove work_kt")
}

fun main(args: Array<String>) {
    val work = File("work_kt")
    removeWork(work)
    File(work, "docs").mkdirs()
    File("docs/input.txt").copyTo(File(work, "docs/input.txt"))

    val oldPaths = arrayOf("docs/input.txt", "docs")
    val newPaths = arrayOf("docs/output.txt", "mydocs")
    var oldFile: File
    var newFile: File
    for (i in 0 until oldPaths.size) {
        oldFile = File(work, oldPaths[i])
        newFile = File(work, newPaths[i])
        var renamed = oldFile.renameTo(newFile)
        var attempt = 0
        while (!renamed && attempt < 100) {
            Thread.sleep(20)
            renamed = oldFile.renameTo(newFile)
            attempt++
        }
        if (renamed)
            println("Renamed ${oldPaths[i]} to ${newPaths[i]}")
        else
            println("${oldPaths[i]} could not be renamed")
    }
    println("mydocs/output.txt exists: ${File(work, "mydocs/output.txt").exists()}")
    removeWork(work)
    println("Filesystem root: skipped (needs administrator rights)")
}
