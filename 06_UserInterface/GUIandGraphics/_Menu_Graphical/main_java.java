// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The script below does what a user would: it opens the menu and clicks item 3. The page then calls uiSubmit, which ends the program.
// Note (Mac): run it with `java -XstartOnFirstThread`; a Mac opens windows only on the program's first thread, and Java starts main on another.
import java.lang.foreign.*;
import java.lang.invoke.*;
import java.nio.file.*;

public class Main {
    static final ValueLayout.OfInt INT = ValueLayout.JAVA_INT;
    static final AddressLayout POINTER = ValueLayout.ADDRESS;
    static final Linker LINKER = Linker.nativeLinker();
    static final SymbolLookup WEBVIEW = library();

    // verify.ts gives the path of the library it built; otherwise the system looks for it by name.
    static SymbolLookup library() {
        String path = System.getenv("EXAMPLE_LIBRARY");
        return SymbolLookup.libraryLookup(path != null ? path : System.mapLibraryName("webview"), Arena.global());
    }

    static MethodHandle function(String name, MemoryLayout result, MemoryLayout... parameters) {
        return LINKER.downcallHandle(WEBVIEW.find(name).orElseThrow(), FunctionDescriptor.of(result, parameters));
    }

    static final MethodHandle CREATE = function("webview_create", POINTER, INT, POINTER);
    static final MethodHandle DESTROY = function("webview_destroy", INT, POINTER);
    static final MethodHandle RUN = function("webview_run", INT, POINTER);
    static final MethodHandle TERMINATE = function("webview_terminate", INT, POINTER);
    static final MethodHandle SET_TITLE = function("webview_set_title", INT, POINTER, POINTER);
    static final MethodHandle SET_SIZE = function("webview_set_size", INT, POINTER, INT, INT, INT);
    static final MethodHandle BIND = function("webview_bind", INT, POINTER, POINTER, POINTER, POINTER);
    static final MethodHandle INIT = function("webview_init", INT, POINTER, POINTER);
    static final MethodHandle SET_HTML = function("webview_set_html", INT, POINTER, POINTER);

    // The page's arguments arrive as a JSON list, here ["..."].
    static String first(MemorySegment arguments) {
        String text = arguments.reinterpret(Long.MAX_VALUE).getString(0);
        return text.substring(2, text.length() - 2);
    }

    static void printLine(MemorySegment id, MemorySegment arguments, MemorySegment unused) {
        System.out.println(first(arguments));
    }

    static void submit(MemorySegment id, MemorySegment arguments, MemorySegment window) {
        System.out.println("You chose : " + first(arguments));
        try {
            TERMINATE.invoke(window);
        } catch (Throwable e) { // an error must not pass through the library's code
            System.out.println(e);
        }
    }

    static MemorySegment callback(String name, Arena arena) throws ReflectiveOperationException {
        MethodHandle target = MethodHandles.lookup().findStatic(Main.class, name,
            MethodType.methodType(void.class, MemorySegment.class, MemorySegment.class, MemorySegment.class));
        return LINKER.upcallStub(target, FunctionDescriptor.ofVoid(POINTER, POINTER, POINTER), arena);
    }

    public static void main(String[] args) throws Throwable {
        String html = Files.readString(Path.of("rsc/index.html"));
        try (Arena arena = Arena.ofConfined()) {
            MemorySegment window = (MemorySegment) CREATE.invokeExact(0, MemorySegment.NULL);
            if (window.address() == 0) {
                System.out.println("Window not created");
                System.exit(1);
            }
            SET_TITLE.invoke(window, arena.allocateFrom("M E N U"));
            SET_SIZE.invoke(window, 500, 450, 0);
            BIND.invoke(window, arena.allocateFrom("printLine"), callback("printLine", arena), MemorySegment.NULL);
            BIND.invoke(window, arena.allocateFrom("uiSubmit"), callback("submit", arena), window);
            INIT.invoke(window, arena.allocateFrom("window.addEventListener('DOMContentLoaded', () => { const items = [...document.querySelectorAll('.dropdown-item')]; printLine('Menu items: ' + items.length); items.forEach(item => printLine(item.textContent)); document.getElementById('main-menu-btn').click(); setTimeout(() => { printLine('Menu item invoked: 3'); items[2].click(); }, 1000); });"));
            SET_HTML.invoke(window, arena.allocateFrom(html));
            System.out.println("Window created: M E N U");
            RUN.invoke(window); // until submit ends it
            DESTROY.invoke(window);
        }
        System.out.println("Window closed");
    }
}
