// Rosetta Code: Terminal control/Positional read - https://rosettacode.org/wiki/Terminal_control/Positional_read
// Transliterated from main_c.c (Rosetta Code has no Java solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import java.lang.foreign.Arena;
import java.lang.foreign.FunctionDescriptor;
import java.lang.foreign.Linker;
import java.lang.foreign.MemorySegment;
import java.lang.foreign.SymbolLookup;
import java.lang.foreign.ValueLayout;
import java.lang.invoke.MethodHandle;

public class Main {
    public static void main(String[] args) throws Throwable {
        String[] grid = {
            "T@4;4G,XIJ", ">C+PE0)RM;", "JEV6B/8E?H", "FSC>41UIGR", "V>41JMXMOW",
            "IY0*KH6M;B", "-6<UL*>DU7", "MZ))<5D:B8", ".@UB/P6UQ)", "<9HYH)<ZJF"
        };
        for (String line : grid) {
            System.out.println(line);
        }
        System.out.flush();

        char c = grid[5].charAt(2); // the program's own copy (D65 fallback)

        // On a real console, read the character back from the screen instead.
        if (System.console() != null && System.console().isTerminal()) {
            Linker linker = Linker.nativeLinker();
            try (Arena arena = Arena.ofConfined()) {
                SymbolLookup kernel32 = SymbolLookup.libraryLookup("kernel32", arena);
                MethodHandle getStdHandle = linker.downcallHandle(kernel32.find("GetStdHandle").orElseThrow(),
                        FunctionDescriptor.of(ValueLayout.ADDRESS, ValueLayout.JAVA_INT));
                MethodHandle getInfo = linker.downcallHandle(kernel32.find("GetConsoleScreenBufferInfo").orElseThrow(),
                        FunctionDescriptor.of(ValueLayout.JAVA_INT, ValueLayout.ADDRESS, ValueLayout.ADDRESS));
                MethodHandle readChar = linker.downcallHandle(kernel32.find("ReadConsoleOutputCharacterW").orElseThrow(),
                        FunctionDescriptor.of(ValueLayout.JAVA_INT, ValueLayout.ADDRESS, ValueLayout.ADDRESS,
                                ValueLayout.JAVA_INT, ValueLayout.JAVA_INT, ValueLayout.ADDRESS));
                MemorySegment info = arena.allocate(22); // CONSOLE_SCREEN_BUFFER_INFO
                MemorySegment console = (MemorySegment) getStdHandle.invokeExact(-11); // STD_OUTPUT_HANDLE
                if ((int) getInfo.invokeExact(console, info) != 0) {
                    int cursorY = info.get(ValueLayout.JAVA_SHORT_UNALIGNED, 6); // dwCursorPosition.Y
                    int coord = 2 | ((cursorY - 10 + 5) << 16); // column 3, row 6 of the grid
                    MemorySegment buf = arena.allocate(2);
                    MemorySegment len = arena.allocate(4);
                    if ((int) readChar.invokeExact(console, buf, 1, coord, len) != 0
                            && len.get(ValueLayout.JAVA_INT_UNALIGNED, 0) > 0) {
                        c = (char) buf.get(ValueLayout.JAVA_SHORT_UNALIGNED, 0);
                    }
                }
            }
        }

        System.out.println("Character at column 3, row 6 = " + c);
    }
}
