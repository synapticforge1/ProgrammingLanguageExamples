// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Transliterated from main_java.java. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The script below does what a user would: it opens the menu and clicks item 3. The page then calls uiSubmit, which ends the program.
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
    private fun first(arguments: MemorySegment) =
        arguments.reinterpret(Long.MAX_VALUE).getString(0).removeSurrounding("[\"", "\"]")

    @JvmStatic
    fun printLine(id: MemorySegment, arguments: MemorySegment, unused: MemorySegment) = println(first(arguments))

    @JvmStatic
    fun submit(id: MemorySegment, arguments: MemorySegment, window: MemorySegment) {
        println("You chose : " + first(arguments))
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
        setTitle.invokeWithArguments(window, arena.allocateFrom("M E N U"))
        setSize.invokeWithArguments(window, 500, 450, 0)
        bind.invokeWithArguments(window, arena.allocateFrom("printLine"), Page.callback("printLine", arena), MemorySegment.NULL)
        bind.invokeWithArguments(window, arena.allocateFrom("uiSubmit"), Page.callback("submit", arena), window)
        init.invokeWithArguments(window, arena.allocateFrom("window.addEventListener('DOMContentLoaded', () => { const items = [...document.querySelectorAll('.dropdown-item')]; printLine('Menu items: ' + items.length); items.forEach(item => printLine(item.textContent)); document.getElementById('main-menu-btn').click(); setTimeout(() => { printLine('Menu item invoked: 3'); items[2].click(); }, 1000); });"))
        setHtml.invokeWithArguments(window, arena.allocateFrom(html))
        println("Window created: M E N U")
        run.invokeWithArguments(window) // until submit ends it
        destroy.invokeWithArguments(window)
    }
    println("Window closed")
}
