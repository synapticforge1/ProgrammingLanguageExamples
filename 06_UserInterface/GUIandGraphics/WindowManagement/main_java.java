// Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The page calls runSteps, which does everything once, and then closes the window. The buttons of the page work too.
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
    static final MethodHandle GET_WINDOW = function("webview_get_window", POINTER, POINTER);
    static final MethodHandle EVAL = function("webview_eval", INT, POINTER, POINTER);

    // These functions are in window.cc, which verify.ts builds into the library.
    static int window(String name, MemorySegment handle) throws Throwable {
        return (int) function("window_" + name, INT, POINTER).invoke(handle);
    }

    static void change(String name, MemorySegment handle) throws Throwable {
        LINKER.downcallHandle(WEBVIEW.find("window_" + name).orElseThrow(), FunctionDescriptor.ofVoid(POINTER)).invoke(handle);
    }

    static void change(String name, MemorySegment handle, int a, int b) throws Throwable {
        LINKER.downcallHandle(WEBVIEW.find("window_" + name).orElseThrow(), FunctionDescriptor.ofVoid(POINTER, INT, INT))
            .invoke(handle, a, b);
    }

    // Does each thing once and prints what the system then reports.
    static void runSteps(MemorySegment id, MemorySegment arguments, MemorySegment window) {
        try (Arena arena = Arena.ofConfined()) {
            MemorySegment handle = (MemorySegment) GET_WINDOW.invoke(window);
            change("hide", handle);
            System.out.println("Window hidden: visible=" + (window("visible", handle) != 0));
            change("show", handle);
            System.out.println("Window shown: visible=" + (window("visible", handle) != 0));
            change("minimize", handle);
            System.out.println("Window minimized: minimized=" + (window("minimized", handle) != 0));
            change("restore", handle);
            System.out.println("Window restored: minimized=" + (window("minimized", handle) != 0) + " maximized=" + (window("maximized", handle) != 0));
            change("maximize", handle);
            System.out.println("Window maximized: maximized=" + (window("maximized", handle) != 0));
            change("restore", handle);
            System.out.println("Window restored: minimized=" + (window("minimized", handle) != 0) + " maximized=" + (window("maximized", handle) != 0));
            change("move", handle, 100, 80);
            System.out.println("Window moved: x=" + window("x", handle) + " y=" + window("y", handle));
            change("resize", handle, 640, 480);
            System.out.println("Window resized: width=" + window("width", handle) + " height=" + window("height", handle));
            EVAL.invoke(window, arena.allocateFrom("setTimeout(uiTerminate, 1000)"));
        } catch (Throwable e) { // an error must not pass through the library's code
            System.out.println(e);
        }
    }

    // The three buttons of the page.
    static void maximize(MemorySegment id, MemorySegment arguments, MemorySegment window) {
        try {
            MemorySegment handle = (MemorySegment) GET_WINDOW.invoke(window);
            change(window("maximized", handle) != 0 ? "restore" : "maximize", handle);
        } catch (Throwable e) { // an error must not pass through the library's code
            System.out.println(e);
        }
    }

    static void minimize(MemorySegment id, MemorySegment arguments, MemorySegment window) {
        try {
            change("minimize", (MemorySegment) GET_WINDOW.invoke(window));
        } catch (Throwable e) { // an error must not pass through the library's code
            System.out.println(e);
        }
    }

    static void terminate(MemorySegment id, MemorySegment arguments, MemorySegment window) {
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
            SET_TITLE.invoke(window, arena.allocateFrom("Universal Window Manager"));
            SET_SIZE.invoke(window, 800, 600, 0);
            BIND.invoke(window, arena.allocateFrom("runSteps"), callback("runSteps", arena), window);
            BIND.invoke(window, arena.allocateFrom("uiMaximize"), callback("maximize", arena), window);
            BIND.invoke(window, arena.allocateFrom("uiMinimize"), callback("minimize", arena), window);
            BIND.invoke(window, arena.allocateFrom("uiTerminate"), callback("terminate", arena), window);
            INIT.invoke(window, arena.allocateFrom("window.addEventListener('DOMContentLoaded', () => setTimeout(runSteps, 500));"));
            SET_HTML.invoke(window, arena.allocateFrom(html));
            System.out.println("Window created: Universal Window Manager");
            MemorySegment handle = (MemorySegment) GET_WINDOW.invoke(window);
            RUN.invoke(window); // until terminate ends it
            DESTROY.invoke(window);
            System.out.println("Window closed: exists=" + (window("exists", handle) != 0));
        }
    }
}
