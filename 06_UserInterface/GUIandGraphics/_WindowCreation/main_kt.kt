// Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation
// Transliterated from main_java.java. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// After a second the page calls closeWindow with its heading: the program prints it and closes the window.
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
    // The page's arguments arrive as a JSON list, here ["..."].
    @JvmStatic
    fun closeWindow(id: MemorySegment, arguments: MemorySegment, window: MemorySegment) {
        println("The page shows: " + arguments.reinterpret(Long.MAX_VALUE).getString(0).removeSurrounding("[\"", "\"]"))
        terminate.invokeWithArguments(window)
    }
}

fun main() {
    val html = File("rsc/index.html").readText()
    val segment = MemorySegment::class.java
    val target = MethodHandles.lookup().findStatic(Page::class.java, "closeWindow",
        MethodType.methodType(Void.TYPE, segment, segment, segment))
    Arena.ofConfined().use { arena ->
        val closeWindow = linker.upcallStub(target, FunctionDescriptor.ofVoid(ADDRESS, ADDRESS, ADDRESS), arena)
        val window = create.invokeWithArguments(0, MemorySegment.NULL) as MemorySegment
        if (window.address() == 0L) {
            println("Window not created")
            exitProcess(1)
        }
        setTitle.invokeWithArguments(window, arena.allocateFrom("Hello"))
        setSize.invokeWithArguments(window, 800, 600, 0)
        bind.invokeWithArguments(window, arena.allocateFrom("closeWindow"), closeWindow, window)
        init.invokeWithArguments(window, arena.allocateFrom("window.addEventListener('DOMContentLoaded', () => setTimeout(() => closeWindow(document.querySelector('h1').textContent), 1000));"))
        setHtml.invokeWithArguments(window, arena.allocateFrom(html))
        println("Window created: Hello")
        run.invokeWithArguments(window) // until closeWindow ends it
        destroy.invokeWithArguments(window)
    }
    println("Window closed")
}
