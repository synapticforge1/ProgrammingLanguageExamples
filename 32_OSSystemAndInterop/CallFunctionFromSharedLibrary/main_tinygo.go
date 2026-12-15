// Rosetta Code: Call a function in a shared library - https://rosettacode.org/wiki/Call_a_function_in_a_shared_library
// Adapted from the Rosetta Code Go solution (GFDL 1.3), updated for TinyGo: its syscall.LoadDLL is unimplemented, so cgo calls LoadLibraryA (D27, D45). See ATTRIBUTION.md.
package main

/*
#include <windows.h>

typedef int (*openImageFunc)(const char *s);

static HMODULE loadLib(const char *path) { return LoadLibraryA(path); }
static void *findSym(HMODULE m, const char *name) { return (void *)GetProcAddress(m, name); }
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
	libpath := C.CString(dir + "/fakeimglib.dll")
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
		C.FreeLibrary(imglib)
	} else {
		imghandle = myOpenImage("path/to/image")
	}
	fmt.Printf("opened with handle %d\n", imghandle)
}
