// Rosetta Code: Write to Windows event log - https://rosettacode.org/wiki/Write_to_Windows_event_log
// Adapted from the Rosetta Code Kotlin solution (GFDL 1.3), updated to call ReportEvent through the JDK foreign function API: EventCreate needs administrator rights for a new source (D39). See ATTRIBUTION.md.
import java.lang.foreign.Arena
import java.lang.foreign.FunctionDescriptor
import java.lang.foreign.Linker
import java.lang.foreign.MemorySegment
import java.lang.foreign.SymbolLookup
import java.lang.foreign.ValueLayout
import java.nio.charset.StandardCharsets
import kotlin.system.exitProcess

fun main() {
    val source = "WriteToWindowsEventLog"
    val message = "Rosetta Code example: write to the Windows event log"
    val linker = Linker.nativeLinker()
    Arena.ofConfined().use { arena ->
        val adv = SymbolLookup.libraryLookup("advapi32", arena)
        val register = linker.downcallHandle(
            adv.find("RegisterEventSourceW").orElseThrow(),
            FunctionDescriptor.of(ValueLayout.ADDRESS, ValueLayout.ADDRESS, ValueLayout.ADDRESS)
        )
        val report = linker.downcallHandle(
            adv.find("ReportEventW").orElseThrow(),
            FunctionDescriptor.of(
                ValueLayout.JAVA_INT, ValueLayout.ADDRESS, ValueLayout.JAVA_SHORT, ValueLayout.JAVA_SHORT,
                ValueLayout.JAVA_INT, ValueLayout.ADDRESS, ValueLayout.JAVA_SHORT, ValueLayout.JAVA_INT,
                ValueLayout.ADDRESS, ValueLayout.ADDRESS
            )
        )
        val deregister = linker.downcallHandle(
            adv.find("DeregisterEventSource").orElseThrow(),
            FunctionDescriptor.of(ValueLayout.JAVA_INT, ValueLayout.ADDRESS)
        )

        val src = arena.allocateFrom(source, StandardCharsets.UTF_16LE)
        val msg = arena.allocateFrom(message, StandardCharsets.UTF_16LE)
        val strings = arena.allocate(ValueLayout.ADDRESS)
        strings.set(ValueLayout.ADDRESS, 0L, msg)

        val h = register.invokeWithArguments(MemorySegment.NULL, src) as MemorySegment
        if (h == MemorySegment.NULL) {
            System.err.println("RegisterEventSource failed")
            exitProcess(1)
        }
        // EVENTLOG_INFORMATION_TYPE = 4, category 0, id 1000, no SID, 1 string, no raw data
        val ok = report.invokeWithArguments(
            h, 4.toShort(), 0.toShort(), 1000, MemorySegment.NULL, 1.toShort(), 0, strings, MemorySegment.NULL
        ) as Int
        deregister.invokeWithArguments(h)
        if (ok == 0) {
            System.err.println("ReportEvent failed")
            exitProcess(1)
        }
    }
    println("Wrote event 1000 (Information) from source $source to the Windows Application log")
}
