// Rosetta Code: Terminal control/Unicode output - https://rosettacode.org/wiki/Terminal_control/Unicode_output
// Adapted from the Rosetta Code Kotlin solution (GFDL 1.3), updated for a NULL-safe environment lookup and UTF-8 output. See ATTRIBUTION.md.
// Checks LC_ALL, LC_CTYPE, then LANG (first one set) for "UTF"; a miss only prints a note on stderr (D65: output is deterministic under verify). Always writes the UTF-8 bytes of U+25B3.
import java.io.FileDescriptor
import java.io.FileOutputStream
import java.io.PrintStream

fun main(args: Array<String>) {
    val loc = listOf("LC_ALL", "LC_CTYPE", "LANG").map { System.getenv(it) }.firstOrNull { !it.isNullOrEmpty() } ?: ""
    val supportsUnicode = "UTF" in loc.uppercase()
    if (!supportsUnicode)
        System.err.println("Unicode support is not announced by the locale.")
    val out = PrintStream(FileOutputStream(FileDescriptor.out), true, "UTF-8")
    out.println("\u25b3")
}
