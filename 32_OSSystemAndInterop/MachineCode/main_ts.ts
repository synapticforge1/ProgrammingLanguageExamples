// Rosetta Code: Machine code - https://rosettacode.org/wiki/Machine_code
// Transliterated from main_js.js (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Replaces the Ackermann C code that stood in main_ts.ts (D17).
const k32 = Deno.dlopen("kernel32.dll", {
  VirtualAlloc: { parameters: ["pointer", "usize", "u32", "u32"], result: "pointer" },
  VirtualFree: { parameters: ["pointer", "usize", "u32"], result: "i32" },
} as const);

// mov eax, ecx ; add eax, edx ; ret   (Windows x64: arguments in ECX, EDX)
const code = new Uint8Array([0x89, 0xc8, 0x01, 0xd0, 0xc3]);
// MEM_COMMIT|MEM_RESERVE, PAGE_EXECUTE_READWRITE
const buf = k32.symbols.VirtualAlloc(null, code.length, 0x1000 | 0x2000, 0x40);
if (buf === null) throw new Error("VirtualAlloc failed");
new Uint8Array(Deno.UnsafePointerView.getArrayBuffer(buf, code.length)).set(code);
const add = new Deno.UnsafeFnPointer(buf, { parameters: ["i32", "i32"], result: "i32" } as const);
const c = add.call(7, 12);
k32.symbols.VirtualFree(buf, 0, 0x8000); // MEM_RELEASE
console.log(c);
k32.close();
