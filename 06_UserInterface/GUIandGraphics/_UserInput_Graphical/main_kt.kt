// Rosetta Code: User input/Graphical - https://rosettacode.org/wiki/User_input/Graphical
// Transliterated from main_java.java. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The script below does what a user would: it fills the two fields and clicks Submit. The page then calls uiSubmit, which ends the program.
// Note (Mac): run it with `java -XstartOnFirstThread`; a Mac opens windows only on the program's first thread, and Java starts main on another.
import java.io.File
import java.lang.foreign.*
import java.lang.foreign.ValueLayout.ADDRESS
import java.lang.foreign.ValueLayout.JAVA_INT
import java.lang.invoke.MethodHandle
import java.lang.invoke.MethodHandles
import java.lang.invoke.MethodType
import kotlin.system.exitProcess

val linker: Linker = Linker.nativeLinker()

// verify.ts gives the path of the library it built; otherwise the system looks for it by name.
val webview: SymbolLookup =
    SymbolLookup.libraryLookup(System.getenv("EXAMPLE_LIBRARY") ?: System.mapLibraryName("webview"), Arena.global())

fun function(name: String, result: MemoryLayout, vararg parameters: MemoryLayout): MethodHandle =
    linker.downcallHandle(webview.find(name).orElseThrow(), FunctionDescriptor.of(result, *parameters))

val create = function("webview_create", ADDRESS, JAVA_INT, ADDRESS)
val destroy = function("webview_destroy", JAVA_INT, ADDRESS)
val run = function("webview_run", JAVA_INT, ADDRESS)
val terminate = function("webview_terminate", JAVA_INT, ADDRESS)
val setTitle = function("webview_set_title", JAVA_INT, ADDRESS, ADDRESS)
val setSize = function("webview_set_size", JAVA_INT, ADDRESS, JAVA_INT, JAVA_INT, JAVA_INT)
val bind = function("webview_bind", JAVA_INT, ADDRESS, ADDRESS, ADDRESS, ADDRESS)
val init = function("webview_init", JAVA_INT, ADDRESS, ADDRESS)
val setHtml = function("webview_set_html", JAVA_INT, ADDRESS, ADDRESS)

object Page {
    // The page's arguments arrive as a JSON list, here ["75000","Hello, World"]. Text with quotes or backslashes needs a JSON parser.
    @JvmStatic
    fun submit(id: MemorySegment, arguments: MemorySegment, window: MemorySegment) {
        val (number, text) = arguments.reinterpret(Long.MAX_VALUE).getString(0)
            .removeSurrounding("[\"", "\"]").split("\",\"", limit = 2)
        println("String entered: $text")
        println("Integer entered: ${number.toInt()}")
        terminate.invokeWithArguments(window)
    }
}

fun main() {
    val html = File("rsc/index.html").readText()
    val segment = MemorySegment::class.java
    val target = MethodHandles.lookup().findStatic(Page::class.java, "submit",
        MethodType.methodType(Void.TYPE, segment, segment, segment))
    Arena.ofConfined().use { arena ->
        val submit = linker.upcallStub(target, FunctionDescriptor.ofVoid(ADDRESS, ADDRESS, ADDRESS), arena)
        val window = create.invokeWithArguments(0, MemorySegment.NULL) as MemorySegment
        if (window.address() == 0L) {
            println("Window not created")
            exitProcess(1)
        }
        setTitle.invokeWithArguments(window, arena.allocateFrom("Input Example"))
        setSize.invokeWithArguments(window, 400, 300, 0)
        bind.invokeWithArguments(window, arena.allocateFrom("uiSubmit"), submit, window)
        init.invokeWithArguments(window, arena.allocateFrom("window.addEventListener('DOMContentLoaded', () => { document.getElementById('strInput').value = 'Hello, World'; document.getElementById('numInput').value = '75000'; setTimeout(() => document.getElementById('submitBtn').click(), 1000); });"))
        setHtml.invokeWithArguments(window, arena.allocateFrom(html))
        println("Window created")
        run.invokeWithArguments(window) // until submit ends it
        destroy.invokeWithArguments(window)
    }
    println("Window closed")
}
