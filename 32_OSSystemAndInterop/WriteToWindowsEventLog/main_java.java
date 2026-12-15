// Rosetta Code: Write to Windows event log - https://rosettacode.org/wiki/Write_to_Windows_event_log
// Adapted from the Rosetta Code Java solution (GFDL 1.3), updated to call ReportEvent through the Java 25 foreign function API: EventCreate needs administrator rights for a new source (D39). See ATTRIBUTION.md.
import java.lang.foreign.Arena;
import java.lang.foreign.FunctionDescriptor;
import java.lang.foreign.Linker;
import java.lang.foreign.MemorySegment;
import java.lang.foreign.SymbolLookup;
import java.lang.foreign.ValueLayout;
import java.lang.invoke.MethodHandle;
import java.nio.charset.StandardCharsets;

public class Main {
    public static void main(String[] args) throws Throwable {
        String source = "WriteToWindowsEventLog";
        String message = "Rosetta Code example: write to the Windows event log";
        Linker linker = Linker.nativeLinker();
        try (Arena arena = Arena.ofConfined()) {
            SymbolLookup adv = SymbolLookup.libraryLookup("advapi32", arena);
            MethodHandle register = linker.downcallHandle(adv.find("RegisterEventSourceW").orElseThrow(),
                FunctionDescriptor.of(ValueLayout.ADDRESS, ValueLayout.ADDRESS, ValueLayout.ADDRESS));
            MethodHandle report = linker.downcallHandle(adv.find("ReportEventW").orElseThrow(),
                FunctionDescriptor.of(ValueLayout.JAVA_INT, ValueLayout.ADDRESS, ValueLayout.JAVA_SHORT,
                    ValueLayout.JAVA_SHORT, ValueLayout.JAVA_INT, ValueLayout.ADDRESS, ValueLayout.JAVA_SHORT,
                    ValueLayout.JAVA_INT, ValueLayout.ADDRESS, ValueLayout.ADDRESS));
            MethodHandle deregister = linker.downcallHandle(adv.find("DeregisterEventSource").orElseThrow(),
                FunctionDescriptor.of(ValueLayout.JAVA_INT, ValueLayout.ADDRESS));

            MemorySegment src = arena.allocateFrom(source, StandardCharsets.UTF_16LE);
            MemorySegment msg = arena.allocateFrom(message, StandardCharsets.UTF_16LE);
            MemorySegment strings = arena.allocate(ValueLayout.ADDRESS);
            strings.set(ValueLayout.ADDRESS, 0, msg);

            MemorySegment h = (MemorySegment) register.invokeExact(MemorySegment.NULL, src);
            if (h.equals(MemorySegment.NULL)) {
                System.err.println("RegisterEventSource failed");
                System.exit(1);
            }
            // EVENTLOG_INFORMATION_TYPE = 4, category 0, id 1000, no SID, 1 string, no raw data
            int ok = (int) report.invokeExact(h, (short) 4, (short) 0, 1000, MemorySegment.NULL, (short) 1, 0,
                strings, MemorySegment.NULL);
            int unused = (int) deregister.invokeExact(h);
            if (ok == 0) {
                System.err.println("ReportEvent failed");
                System.exit(1);
            }
        }
        System.out.println("Wrote event 1000 (Information) from source " + source + " to the Windows Application log");
    }
}
