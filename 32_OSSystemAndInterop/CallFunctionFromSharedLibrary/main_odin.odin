// Rosetta Code: Call a function in a shared library - https://rosettacode.org/wiki/Call_a_function_in_a_shared_library
// Transliterated from main_c.c (the Rosetta Code Odin solution calls a different library, kernel32 Beep). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:dynlib"
import "core:fmt"
import "core:os"
import "core:strings"

handle := -1

my_open_image :: proc(path: string) -> i32 {
	fmt.eprintfln("internal openimage opens %s", path)
	handle += 1
	return i32(handle)
}

main :: proc() {
	dir := os.get_env("EXAMPLE_BUILD_DIR", context.allocator)
	if dir == "" {
		dir = "."
	}
	name := "libfakeimglib.so"
	when ODIN_OS == .Windows {
		name = "fakeimglib.dll"
	}
	path := strings.concatenate({dir, "/", name})

	imghandle: i32
	lib, ok := dynlib.load_library(path)
	if ok {
		sym, found := dynlib.symbol_address(lib, "openimage")
		if found {
			open_image := cast(proc "c" (s: cstring) -> i32)sym
			imghandle = open_image("path/to/image")
		} else {
			imghandle = my_open_image("path/to/image")
		}
		dynlib.unload_library(lib)
	} else {
		// Either fakeimglib or openimage() is missing.
		imghandle = my_open_image("path/to/image")
	}
	fmt.printfln("opened with handle %d", imghandle)
}
