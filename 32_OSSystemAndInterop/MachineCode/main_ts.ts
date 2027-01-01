// Rosetta Code: Machine code - https://rosettacode.org/wiki/Machine_code
// Transliterated from main_c.c (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Replaces the Ackermann C code that stood in main_ts.ts (D17).
import { CFunction, dlopen, toArrayBuffer } from "bun:ffi";

const k32 = dlopen("kernel32.dll", {
  VirtualAlloc: { args: ["ptr", "u64", "u32", "u32"], returns: "ptr" },
  VirtualFree: { args: ["ptr", "u64", "u32"], returns: "i32" },
});

// mov eax, ecx ; add eax, edx ; ret   (Windows x64: arguments in ECX, EDX)
const code = new Uint8Array([0x89, 0xc8, 0x01, 0xd0, 0xc3]);
// MEM_COMMIT|MEM_RESERVE, PAGE_EXECUTE_READWRITE
const buf = k32.symbols.VirtualAlloc(null, code.length, 0x1000 | 0x2000, 0x40);
if (buf === null) throw new Error("VirtualAlloc failed");
new Uint8Array(toArrayBuffer(buf, 0, code.length)).set(code);
const add = CFunction({ ptr: buf, args: ["i32", "i32"], returns: "i32" });
const c = add(7, 12);
k32.symbols.VirtualFree(buf, 0, 0x8000); // MEM_RELEASE
console.log(c);
k32.close();
