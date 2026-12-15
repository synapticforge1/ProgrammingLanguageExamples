// Rosetta Code: Call a function in a shared library - https://rosettacode.org/wiki/Call_a_function_in_a_shared_library
// Transliterated from main_c.c (Rosetta Code has no C++ solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <cstdio>
#include <cstdlib>
#include <string>
#ifdef _WIN32
#include <windows.h>
static const char *LIB_NAME = "fakeimglib.dll";
#else
#include <dlfcn.h>
static const char *LIB_NAME = "libfakeimglib.so";
#endif

using OpenImageFn = int (*)(const char *);

static int myopenimage(const char *in) {
    static int handle = 0;
    std::fprintf(stderr, "internal openimage opens %s...\n", in);
    return handle++;
}

int main() {
    const char *dir = std::getenv("EXAMPLE_BUILD_DIR");
    std::string path = std::string(dir ? dir : ".") + "/" + LIB_NAME;
    OpenImageFn ext = nullptr;
#ifdef _WIN32
    HMODULE lib = LoadLibraryA(path.c_str());
    if (lib) ext = reinterpret_cast<OpenImageFn>(GetProcAddress(lib, "openimage"));
#else
    void *lib = dlopen(path.c_str(), RTLD_LAZY);
    if (lib) ext = reinterpret_cast<OpenImageFn>(dlsym(lib, "openimage"));
#endif
    int imghandle = ext ? ext("path/to/image") : myopenimage("path/to/image");
    std::printf("opened with handle %d\n", imghandle);
    if (lib) {
#ifdef _WIN32
        FreeLibrary(lib);
#else
        dlclose(lib);
#endif
    }
    return 0;
}
