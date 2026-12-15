// Rosetta Code: Machine code - https://rosettacode.org/wiki/Machine_code
// Transliterated from main_c.c (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <windows.h>

fn C.VirtualAlloc(addr voidptr, size usize, alloc_type u32, protect u32) voidptr
fn C.VirtualFree(addr voidptr, size usize, free_type u32) int

type AddFn = fn (a int, b int) int

fn main() {
	// mov eax, ecx ; add eax, edx ; ret   (Windows x64: arguments in ECX, EDX)
	code := [u8(0x89), 0xC8, 0x01, 0xD0, 0xC3]
	// MEM_COMMIT|MEM_RESERVE, PAGE_EXECUTE_READWRITE
	buf := C.VirtualAlloc(unsafe { nil }, usize(code.len), 0x1000 | 0x2000, 0x40)
	if buf == unsafe { nil } {
		panic('VirtualAlloc failed')
	}
	unsafe { vmemcpy(buf, code.data, code.len) }
	f := unsafe { AddFn(buf) }
	c := f(7, 12)
	C.VirtualFree(buf, 0, 0x8000) // MEM_RELEASE
	println(c)
}
