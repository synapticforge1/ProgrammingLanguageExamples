// Rosetta Code: Machine code - https://rosettacode.org/wiki/Machine_code
// Transliterated from main_c.c (Rosetta Code has no JavaScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import { dlopen, CFunction, FFIType, toArrayBuffer } from "bun:ffi";

const k32 = dlopen("kernel32.dll", {
  VirtualAlloc: { args: [FFIType.ptr, FFIType.u64, FFIType.u32, FFIType.u32], returns: FFIType.ptr },
  VirtualFree: { args: [FFIType.ptr, FFIType.u64, FFIType.u32], returns: FFIType.i32 },
});

// mov eax, ecx ; add eax, edx ; ret   (Windows x64: arguments in ECX, EDX)
const code = new Uint8Array([0x89, 0xc8, 0x01, 0xd0, 0xc3]);
// MEM_COMMIT|MEM_RESERVE, PAGE_EXECUTE_READWRITE
const buf = k32.symbols.VirtualAlloc(null, code.length, 0x1000 | 0x2000, 0x40);
if (!buf) throw new Error("VirtualAlloc failed");
new Uint8Array(toArrayBuffer(buf, 0, code.length)).set(code);
const add = CFunction({ ptr: buf, args: [FFIType.i32, FFIType.i32], returns: FFIType.i32 });
const c = add(7, 12);
k32.symbols.VirtualFree(buf, 0, 0x8000); // MEM_RELEASE
console.log(c);
