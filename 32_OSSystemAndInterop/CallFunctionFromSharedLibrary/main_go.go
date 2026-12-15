// Rosetta Code: Call a function in a shared library - https://rosettacode.org/wiki/Call_a_function_in_a_shared_library
// Adapted from the Rosetta Code Go solution (GFDL 1.3), updated to load the library with syscall.LoadDLL on Windows (no cgo, D45). See ATTRIBUTION.md.
package main

import (
	"fmt"
	"os"
	"syscall"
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
	var imghandle int
	imglib, err := syscall.LoadDLL(dir + "/fakeimglib.dll")
	if err == nil {
		defer imglib.Release()
		if proc, err := imglib.FindProc("openimage"); err == nil {
			fi, _ := syscall.BytePtrFromString("path/to/image")
			r, _, _ := proc.Call(uintptr(unsafe.Pointer(fi)))
			imghandle = int(int32(r))
		} else {
			imghandle = myOpenImage("path/to/image")
		}
	} else {
		imghandle = myOpenImage("path/to/image")
	}
	fmt.Printf("opened with handle %d\n", imghandle)
}
