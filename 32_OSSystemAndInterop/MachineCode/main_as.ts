// Rosetta Code: Machine code - https://rosettacode.org/wiki/Machine_code
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Exempt (D40): WebAssembly cannot execute data as machine code. This version decodes the same x64 byte sequence
// (89 C8 01 D0 C3 = mov eax,ecx / add eax,edx / ret) and interprets it on a register file.
// Registers by x86 number: eax ecx edx ebx esp ebp esi edi.
function run(code: StaticArray<u8>, a: i32, b: i32): i32 {
  const regs = new StaticArray<i32>(8);
  regs[1] = a; // ecx (Windows x64 first argument)
  regs[2] = b; // edx (second argument)
  let pc = 0;
  while (true) {
    const op = code[pc++];
    if (op == 0xc3) break; // ret
    const modrm = code[pc++];
    const reg = (modrm >> 3) & 7;
    const rm = modrm & 7;
    if (op == 0x89) regs[rm] = regs[reg]; // mov r/m32, r32
    else if (op == 0x01) regs[rm] = regs[rm] + regs[reg]; // add r/m32, r32
  }
  return regs[0];
}

const code: StaticArray<u8> = [0x89, 0xc8, 0x01, 0xd0, 0xc3];
console.log(run(code, 7, 12).toString());
