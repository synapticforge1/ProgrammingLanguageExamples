// Rosetta Code: Read a file character by character/UTF8 - https://rosettacode.org/wiki/Read_a_file_character_by_character/UTF8
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.io.File
import java.io.PrintStream

const val EOF = -1

fun main(args: Array<String>) {
    val out = PrintStream(System.out, false, "UTF-8")
    val reader = File("rsc/input.txt").reader()  // uses UTF-8 by default
    reader.use {
        while (true) {
            val c = reader.read()
            if (c == EOF) break
            out.print(c.toChar()) // echo to console
            out.print('\n')
        }
    }
    out.flush()
}
