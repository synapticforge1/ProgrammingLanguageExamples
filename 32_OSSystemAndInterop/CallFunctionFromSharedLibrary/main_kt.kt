// Rosetta Code: Call a function in a shared library - https://rosettacode.org/wiki/Call_a_function_in_a_shared_library
// Adapted from the Rosetta Code Kotlin solution (GFDL 1.3), updated for Kotlin/JVM: the JDK's Foreign Function & Memory API replaces Kotlin Native's dlopen. See ATTRIBUTION.md.
import java.lang.foreign.Arena
import java.lang.foreign.FunctionDescriptor
import java.lang.foreign.Linker
import java.lang.foreign.SymbolLookup
import java.lang.foreign.ValueLayout
import java.nio.file.Path

var handle = 0

fun myOpenImage(s: String): Int {
    System.err.println("internal openImage opens $s...")
    return handle++
}

fun main() {
    val dir = System.getenv("EXAMPLE_BUILD_DIR") ?: "."
    val name = if (System.getProperty("os.name").startsWith("Windows")) "fakeimglib.dll" else "libfakeimglib.so"
    val imgHandle: Int = try {
        Arena.ofConfined().use { arena ->
            val lib = SymbolLookup.libraryLookup(Path.of(dir, name), arena)
            val openimage = Linker.nativeLinker().downcallHandle(
                lib.find("openimage").orElseThrow(),
                FunctionDescriptor.of(ValueLayout.JAVA_INT, ValueLayout.ADDRESS))
            openimage.invokeWithArguments(arena.allocateFrom("path/to/image")) as Int
        }
    } catch (e: Throwable) {
        myOpenImage("path/to/image")
    }
    println("opened with handle $imgHandle")
}
