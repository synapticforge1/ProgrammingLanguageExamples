// Rosetta Code: Machine code - https://rosettacode.org/wiki/Machine_code
// Transliterated from main_c.c (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:mem"
import win "core:sys/windows"

main :: proc() {
	// mov eax, ecx ; add eax, edx ; ret   (Windows x64: arguments in ECX, EDX)
	code := [5]u8{0x89, 0xC8, 0x01, 0xD0, 0xC3}
	// MEM_COMMIT|MEM_RESERVE, PAGE_EXECUTE_READWRITE
	buf := win.VirtualAlloc(nil, len(code), win.MEM_COMMIT | win.MEM_RESERVE, win.PAGE_EXECUTE_READWRITE)
	if buf == nil {
		panic("VirtualAlloc failed")
	}
	mem.copy(buf, &code[0], len(code))
	f := (proc "c" (a, b: i32) -> i32)(buf)
	c := f(7, 12)
	win.VirtualFree(buf, 0, win.MEM_RELEASE)
	fmt.println(c)
}
