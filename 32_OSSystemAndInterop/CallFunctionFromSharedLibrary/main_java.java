// Rosetta Code: Call a function in a shared library - https://rosettacode.org/wiki/Call_a_function_in_a_shared_library
// Adapted from the Rosetta Code Java solution (GFDL 1.3), updated for Java 25: only its structure and fallback remain; the Foreign Function & Memory API replaces its JNI native glue code. See ATTRIBUTION.md.
import java.lang.foreign.*;
import java.lang.invoke.MethodHandle;
import java.nio.file.Path;

public class Main {
    static int handle = -1;

    static int myOpenImage(String path) {
        System.err.println("internal openimage opens " + path);
        return ++handle;
    }

    public static void main(String[] args) {
        String dir = System.getenv("EXAMPLE_BUILD_DIR");
        if (dir == null) dir = ".";
        String name = System.getProperty("os.name").startsWith("Windows") ? "fakeimglib.dll" : "libfakeimglib.so";
        int imghandle;
        try (Arena arena = Arena.ofConfined()) {
            SymbolLookup lib = SymbolLookup.libraryLookup(Path.of(dir, name), arena);
            MethodHandle openimage = Linker.nativeLinker().downcallHandle(
                lib.find("openimage").orElseThrow(),
                FunctionDescriptor.of(ValueLayout.JAVA_INT, ValueLayout.ADDRESS));
            imghandle = (int) openimage.invokeExact(arena.allocateFrom("path/to/image"));
        } catch (Throwable e) {
            // Either fakeimglib or openimage() is missing.
            imghandle = myOpenImage("path/to/image");
        }
        System.out.println("opened with handle " + imghandle);
    }
}
