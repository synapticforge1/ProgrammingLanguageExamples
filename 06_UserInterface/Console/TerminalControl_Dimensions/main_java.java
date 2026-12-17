// Rosetta Code: Terminal control/Dimensions - https://rosettacode.org/wiki/Terminal_control/Dimensions
// Transliterated from main_c.c (Rosetta Code has no Java solution; kernel32 through the java.lang.foreign API). Task text: GFDL 1.3. See ATTRIBUTION.md.
import java.lang.foreign.Arena;
import java.lang.foreign.FunctionDescriptor;
import java.lang.foreign.Linker;
import java.lang.foreign.MemorySegment;
import java.lang.foreign.SymbolLookup;
import java.lang.foreign.ValueLayout;
import java.lang.invoke.MethodHandle;

public class Main {
    public static void main(String[] args) throws Throwable {
        int columns = 80; // fallback when stdout is not a console (D65)
        int rows = 25;
        if (System.console() != null && System.console().isTerminal()) {
            Linker linker = Linker.nativeLinker();
            try (Arena arena = Arena.ofConfined()) {
                SymbolLookup kernel32 = SymbolLookup.libraryLookup("kernel32", arena);
                MethodHandle getStdHandle = linker.downcallHandle(kernel32.find("GetStdHandle").orElseThrow(),
                        FunctionDescriptor.of(ValueLayout.ADDRESS, ValueLayout.JAVA_INT));
                MethodHandle getInfo = linker.downcallHandle(kernel32.find("GetConsoleScreenBufferInfo").orElseThrow(),
                        FunctionDescriptor.of(ValueLayout.JAVA_INT, ValueLayout.ADDRESS, ValueLayout.ADDRESS));
                MemorySegment info = arena.allocate(22); // CONSOLE_SCREEN_BUFFER_INFO
                MemorySegment console = (MemorySegment) getStdHandle.invokeExact(-11); // STD_OUTPUT_HANDLE
                if ((int) getInfo.invokeExact(console, info) != 0) {
                    // srWindow: left, top, right, bottom as shorts at offset 10
                    columns = info.get(ValueLayout.JAVA_SHORT_UNALIGNED, 14) - info.get(ValueLayout.JAVA_SHORT_UNALIGNED, 10) + 1;
                    rows = info.get(ValueLayout.JAVA_SHORT_UNALIGNED, 16) - info.get(ValueLayout.JAVA_SHORT_UNALIGNED, 12) + 1;
                }
            }
        }
        System.out.println("(" + columns + ", " + rows + ")");
    }
}
