// Rosetta Code: Remove lines from a file - https://rosettacode.org/wiki/Remove_lines_from_a_file
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// main copies rsc/input_original.txt into a fresh work_kt/ folder (D82) and cleans up (retries removal: Windows can briefly hold a deleted file); printFile prints the name input.txt with no blank line after the header, to match the shared output.
import java.io.File

fun removeLines(fileName: String, startLine: Int, numLines: Int) {
    require(!fileName.isEmpty() && startLine >= 1 && numLines >= 1)
    val f = File(fileName)
    if (!f.exists()) {
        println("${f.name} does not exist")
        return
    }
    var lines = f.readLines()
    val size = lines.size
    if (startLine > size) {
        println("The starting line is beyond the length of the file")
        return
    }
    var n = numLines
    if (startLine + numLines - 1 > size) {
        println("Attempting to remove some lines which are beyond the end of the file")
        n = size - startLine + 1
    }
    lines = lines.take(startLine - 1) + lines.drop(startLine + n - 1)
    val text = lines.joinToString(System.lineSeparator())
    f.writeText(text)
}

fun printFile(fileName: String, message: String) {
    require(!fileName.isEmpty())
    val f = File(fileName)
    if (!f.exists()) {
        println("${f.name} does not exist")
        return
    }
    println("\nContents of ${f.name} $message:")
    f.forEachLine { println(it) }
}

// Windows can briefly hold a deleted file: retry the removal up to 50 times, 20 ms apart.
fun removeWork(work: File) {
    repeat(50) {
        work.deleteRecursively()
        if (!work.exists()) return
        Thread.sleep(20)
    }
    error("cannot remove work_kt")
}

fun main(args: Array<String>) {
    val work = File("work_kt")
    removeWork(work)
    work.mkdirs()
    val input = "work_kt/input.txt"
    File("rsc/input_original.txt").copyTo(File(input))
    printFile(input, "before removal")
    removeLines(input, 2, 3)
    printFile(input, "after removal of 3 lines starting from the second")
    removeWork(work)
}
