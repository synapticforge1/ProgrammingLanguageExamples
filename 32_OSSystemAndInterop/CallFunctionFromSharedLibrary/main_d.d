// Rosetta Code: Call a function in a shared library - https://rosettacode.org/wiki/Call_a_function_in_a_shared_library
// Transliterated from main_c.c (the Rosetta Code D solution calls a different library, user32 GetDoubleClickTime). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio;
import std.process : environment;
import std.string : toStringz;

version (Windows) {
    import core.sys.windows.windows;
    enum libName = "fakeimglib.dll";
} else {
    import core.sys.posix.dlfcn;
    enum libName = "libfakeimglib.so";
}

extern (C) alias OpenImageFn = int function(const(char)*);

int handle = -1;

int myOpenImage(string path) {
    stderr.writefln("internal openimage opens %s", path);
    return ++handle;
}

void main() {
    immutable dir = environment.get("EXAMPLE_BUILD_DIR", ".");
    immutable path = dir ~ "/" ~ libName;
    OpenImageFn ext = null;
    version (Windows) {
        auto lib = LoadLibraryA(path.toStringz);
        if (lib !is null)
            ext = cast(OpenImageFn) GetProcAddress(lib, "openimage");
    } else {
        auto lib = dlopen(path.toStringz, RTLD_LAZY);
        if (lib !is null)
            ext = cast(OpenImageFn) dlsym(lib, "openimage");
    }
    // Either fakeimglib or openimage() may be missing.
    int imghandle = ext !is null ? ext("path/to/image") : myOpenImage("path/to/image");
    writefln("opened with handle %d", imghandle);
}
