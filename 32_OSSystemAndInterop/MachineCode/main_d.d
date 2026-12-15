// Rosetta Code: Machine code - https://rosettacode.org/wiki/Machine_code
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated for x64 Windows (D40): VirtualAlloc and the Windows x64 calling convention. See ATTRIBUTION.md.
import core.sys.windows.windows;
import std.stdio;

int test(int a, int b) {
    /*
    mov EAX, ECX
    add EAX, EDX
    ret
    */
    immutable ubyte[5] code = [0x89, 0xC8, 0x01, 0xD0, 0xC3];
    alias F = extern(C) int function(int, int);
    void* buf = VirtualAlloc(null, code.length, MEM_COMMIT | MEM_RESERVE, PAGE_EXECUTE_READWRITE);
    if (buf is null) throw new Exception("VirtualAlloc failed");
    (cast(ubyte*) buf)[0 .. code.length] = code[];
    auto f = cast(F) buf;
    immutable c = f(a, b); // Run code.
    VirtualFree(buf, 0, MEM_RELEASE);
    return c;
}

void main() {
    test(7, 12).writeln;
}
