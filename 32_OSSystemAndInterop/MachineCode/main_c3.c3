// Rosetta Code: Machine code - https://rosettacode.org/wiki/Machine_code
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module machinecode;
import std::io;

extern fn void* _virtual_alloc(void* addr, usz size, uint alloc_type, uint protect) @cname("VirtualAlloc");
extern fn int _virtual_free(void* addr, usz size, uint free_type) @cname("VirtualFree");

alias AddFn = fn int(int, int);

fn void main()
{
	// mov eax, ecx ; add eax, edx ; ret   (Windows x64: arguments in ECX, EDX)
	char[5] code = { 0x89, 0xC8, 0x01, 0xD0, 0xC3 };
	// MEM_COMMIT|MEM_RESERVE, PAGE_EXECUTE_READWRITE
	char* buf = (char*)_virtual_alloc(null, code.len, 0x1000 | 0x2000, 0x40);
	assert(buf != null, "VirtualAlloc failed");
	foreach (i, b : code) buf[i] = b;
	AddFn f = bitcast(buf, AddFn);
	int c = f(7, 12);
	_virtual_free(buf, 0, 0x8000); // MEM_RELEASE
	io::printfn("%d", c);
}
