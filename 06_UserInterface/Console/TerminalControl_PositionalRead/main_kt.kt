// Rosetta Code: Terminal control/Positional read - https://rosettacode.org/wiki/Terminal_control/Positional_read
// Adapted from the Rosetta Code Kotlin solution (GFDL 1.3), updated for Kotlin/JVM (java.lang.foreign instead of Kotlin/Native win32 cinterop), a fixed grid and the cursor-relative row; D65: when stdout is not a console it uses the program's own copy of the grid. See ATTRIBUTION.md.
import java.lang.foreign.Arena
import java.lang.foreign.FunctionDescriptor
import java.lang.foreign.Linker
import java.lang.foreign.MemorySegment
import java.lang.foreign.SymbolLookup
import java.lang.foreign.ValueLayout

fun main() {
    val grid = arrayOf(
        "T@4;4G,XIJ", ">C+PE0)RM;", "JEV6B/8E?H", "FSC>41UIGR", "V>41JMXMOW",
        "IY0*KH6M;B", "-6<UL*>DU7", "MZ))<5D:B8", ".@UB/P6UQ)", "<9HYH)<ZJF"
    )
    for (line in grid) println(line)
    System.out.flush()

    var c = grid[5][2] // the program's own copy (D65 fallback)

    // On a real console, read the character back from the screen instead.
    if (System.console()?.isTerminal == true) {
        val linker = Linker.nativeLinker()
        Arena.ofConfined().use { arena ->
            val kernel32 = SymbolLookup.libraryLookup("kernel32", arena)
            val getStdHandle = linker.downcallHandle(kernel32.find("GetStdHandle").orElseThrow(),
                FunctionDescriptor.of(ValueLayout.ADDRESS, ValueLayout.JAVA_INT))
            val getInfo = linker.downcallHandle(kernel32.find("GetConsoleScreenBufferInfo").orElseThrow(),
                FunctionDescriptor.of(ValueLayout.JAVA_INT, ValueLayout.ADDRESS, ValueLayout.ADDRESS))
            val readChar = linker.downcallHandle(kernel32.find("ReadConsoleOutputCharacterW").orElseThrow(),
                FunctionDescriptor.of(ValueLayout.JAVA_INT, ValueLayout.ADDRESS, ValueLayout.ADDRESS,
                    ValueLayout.JAVA_INT, ValueLayout.JAVA_INT, ValueLayout.ADDRESS))
            val info = arena.allocate(22) // CONSOLE_SCREEN_BUFFER_INFO
            val console = getStdHandle.invokeWithArguments(-11) as MemorySegment // STD_OUTPUT_HANDLE
            if (getInfo.invokeWithArguments(console, info) as Int != 0) {
                val cursorY = info.get(ValueLayout.JAVA_SHORT_UNALIGNED, 6L).toInt() // dwCursorPosition.Y
                val coord = 2 or ((cursorY - 10 + 5) shl 16) // column 3, row 6 of the grid
                val buf = arena.allocate(2)
                val len = arena.allocate(4)
                if (readChar.invokeWithArguments(console, buf, 1, coord, len) as Int != 0 &&
                    len.get(ValueLayout.JAVA_INT_UNALIGNED, 0L) > 0) {
                    c = buf.get(ValueLayout.JAVA_SHORT_UNALIGNED, 0L).toInt().toChar()
                }
            }
        }
    }

    println("Character at column 3, row 6 = $c")
}
