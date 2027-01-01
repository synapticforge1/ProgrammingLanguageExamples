// Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
// Transliterated from main_java.java. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The page calls runSteps, which does everything once, and then closes the window. The buttons of the page work too.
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
val getWindow = function("webview_get_window", ADDRESS, ADDRESS)
val evaluate = function("webview_eval", JAVA_INT, ADDRESS, ADDRESS)

object Page {
    // These functions are in window.cc, which verify.ts builds into the library.
    fun get(name: String, handle: MemorySegment) =
        function("window_$name", JAVA_INT, ADDRESS).invokeWithArguments(handle) as Int

    private fun change(name: String, handle: MemorySegment, vararg numbers: Int) {
        val parameters = Array<MemoryLayout>(1 + numbers.size) { if (it == 0) ADDRESS else JAVA_INT }
        linker.downcallHandle(webview.find("window_$name").orElseThrow(), FunctionDescriptor.ofVoid(*parameters))
            .invokeWithArguments(listOf(handle) + numbers.toList())
    }

    private fun handle(window: MemorySegment) = getWindow.invokeWithArguments(window) as MemorySegment

    // Does each thing once and prints what the system then reports.
    @JvmStatic
    fun runSteps(id: MemorySegment, arguments: MemorySegment, window: MemorySegment) {
        val handle = handle(window)
        change("hide", handle)
        println("Window hidden: visible=${get("visible", handle) != 0}")
        change("show", handle)
        println("Window shown: visible=${get("visible", handle) != 0}")
        change("minimize", handle)
        println("Window minimized: minimized=${get("minimized", handle) != 0}")
        change("restore", handle)
        println("Window restored: minimized=${get("minimized", handle) != 0} maximized=${get("maximized", handle) != 0}")
        change("maximize", handle)
        println("Window maximized: maximized=${get("maximized", handle) != 0}")
        change("restore", handle)
        println("Window restored: minimized=${get("minimized", handle) != 0} maximized=${get("maximized", handle) != 0}")
        change("move", handle, 100, 80)
        println("Window moved: x=${get("x", handle)} y=${get("y", handle)}")
        change("resize", handle, 640, 480)
        println("Window resized: width=${get("width", handle)} height=${get("height", handle)}")
        Arena.ofConfined().use { evaluate.invokeWithArguments(window, it.allocateFrom("setTimeout(uiTerminate, 1000)")) }
    }

    // The three buttons of the page.
    @JvmStatic
    fun maximize(id: MemorySegment, arguments: MemorySegment, window: MemorySegment) {
        val handle = handle(window)
        change(if (get("maximized", handle) != 0) "restore" else "maximize", handle)
    }

    @JvmStatic
    fun minimize(id: MemorySegment, arguments: MemorySegment, window: MemorySegment) {
        change("minimize", handle(window))
    }

    @JvmStatic
    fun terminate(id: MemorySegment, arguments: MemorySegment, window: MemorySegment) {
        terminate.invokeWithArguments(window)
    }

    fun callback(name: String, arena: Arena): MemorySegment {
        val segment = MemorySegment::class.java
        val target = MethodHandles.lookup().findStatic(Page::class.java, name,
            MethodType.methodType(Void.TYPE, segment, segment, segment))
        return linker.upcallStub(target, FunctionDescriptor.ofVoid(ADDRESS, ADDRESS, ADDRESS), arena)
    }
}

fun main() {
    val html = File("rsc/index.html").readText()
    Arena.ofConfined().use { arena ->
        val window = create.invokeWithArguments(0, MemorySegment.NULL) as MemorySegment
        if (window.address() == 0L) {
            println("Window not created")
            exitProcess(1)
        }
        setTitle.invokeWithArguments(window, arena.allocateFrom("Universal Window Manager"))
        setSize.invokeWithArguments(window, 800, 600, 0)
        bind.invokeWithArguments(window, arena.allocateFrom("runSteps"), Page.callback("runSteps", arena), window)
        bind.invokeWithArguments(window, arena.allocateFrom("uiMaximize"), Page.callback("maximize", arena), window)
        bind.invokeWithArguments(window, arena.allocateFrom("uiMinimize"), Page.callback("minimize", arena), window)
        bind.invokeWithArguments(window, arena.allocateFrom("uiTerminate"), Page.callback("terminate", arena), window)
        init.invokeWithArguments(window, arena.allocateFrom("window.addEventListener('DOMContentLoaded', () => setTimeout(runSteps, 500));"))
        setHtml.invokeWithArguments(window, arena.allocateFrom(html))
        println("Window created: Universal Window Manager")
        val handle = getWindow.invokeWithArguments(window) as MemorySegment
        run.invokeWithArguments(window) // until terminate ends it
        destroy.invokeWithArguments(window)
        println("Window closed: exists=${Page.get("exists", handle) != 0}")
    }
}
