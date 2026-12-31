// Rosetta Code: Call a function in a shared library - https://rosettacode.org/wiki/Call_a_function_in_a_shared_library
// Adapted from the Rosetta Code Go solution (GFDL 1.3), updated for TinyGo: its syscall.LoadDLL is unimplemented, so cgo calls LoadLibraryA on Windows and dlopen elsewhere (D27, D45, D85). See ATTRIBUTION.md.
package main

/*
#include <stdlib.h>
#ifdef _WIN32
#include <windows.h>
#define LIB_NAME "fakeimglib.dll"
static void *loadLib(const char *path) { return (void *)LoadLibraryA(path); }
static void *findSym(void *lib, const char *name) { return (void *)GetProcAddress((HMODULE)lib, name); }
static void closeLib(void *lib) { FreeLibrary((HMODULE)lib); }
#else
// Note (TinyGo 0.45, Mac): declared here because TinyGo's own macOS headers have no dlfcn.h; 1 is RTLD_LAZY. loadLib and findSym are not
// static because TinyGo 0.45 then defines them twice. A Mac build needs -ldflags='-extldflags "-undefined dynamic_lookup"'.
void *dlopen(const char *path, int mode);
void *dlsym(void *lib, const char *name);
int dlclose(void *lib);
#define LIB_NAME "libfakeimglib.so"
void *loadLib(const char *path) { return dlopen(path, 1); }
void *findSym(void *lib, const char *name) { return dlsym(lib, name); }
static void closeLib(void *lib) { dlclose(lib); }
#endif

typedef int (*openImageFunc)(const char *s);
static int bridge(void *f, const char *s) { return ((openImageFunc)f)(s); }
*/
import "C"

import (
	"fmt"
	"os"
	"unsafe"
)

var handle = -1

func myOpenImage(s string) int {
	fmt.Fprintf(os.Stderr, "internal openImage opens %s...\n", s)
	handle++
	return handle
}

func main() {
	dir := os.Getenv("EXAMPLE_BUILD_DIR")
	if dir == "" {
		dir = "."
	}
	libpath := C.CString(dir + "/" + C.LIB_NAME)
	defer C.free(unsafe.Pointer(libpath))
	imglib := C.loadLib(libpath)
	var imghandle int
	if imglib != nil {
		name := C.CString("openimage")
		defer C.free(unsafe.Pointer(name))
		fp := C.findSym(imglib, name)
		if fp != nil {
			fi := C.CString("path/to/image")
			defer C.free(unsafe.Pointer(fi))
			imghandle = int(C.bridge(fp, fi))
		} else {
			imghandle = myOpenImage("path/to/image")
		}
		C.closeLib(imglib)
	} else {
		imghandle = myOpenImage("path/to/image")
	}
	fmt.Printf("opened with handle %d\n", imghandle)
}
