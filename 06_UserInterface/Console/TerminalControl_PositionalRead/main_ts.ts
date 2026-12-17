// Rosetta Code: Terminal control/Positional read - https://rosettacode.org/wiki/Terminal_control/Positional_read
// Transliterated from main_c.c (Rosetta Code has no TypeScript solution; the old main_ts.ts held unrelated C code). Task text: GFDL 1.3. See ATTRIBUTION.md.
const grid = [
  "T@4;4G,XIJ", ">C+PE0)RM;", "JEV6B/8E?H", "FSC>41UIGR", "V>41JMXMOW",
  "IY0*KH6M;B", "-6<UL*>DU7", "MZ))<5D:B8", ".@UB/P6UQ)", "<9HYH)<ZJF",
];
for (const line of grid) {
  console.log(line);
}

let c = grid[5][2]; // the program's own copy (D65 fallback)

// On a real console, read the character back from the screen instead.
if (Deno.build.os === "windows" && Deno.stdout.isTerminal()) {
  const k32 = Deno.dlopen("kernel32.dll", {
    GetStdHandle: { parameters: ["i32"], result: "pointer" },
    GetConsoleScreenBufferInfo: { parameters: ["pointer", "buffer"], result: "i32" },
    ReadConsoleOutputCharacterW: {
      parameters: ["pointer", "buffer", "u32", "u32", "buffer"],
      result: "i32",
    },
  } as const);
  const conout = k32.symbols.GetStdHandle(-11); // STD_OUTPUT_HANDLE
  const info = new Int16Array(11); // CONSOLE_SCREEN_BUFFER_INFO
  if (k32.symbols.GetConsoleScreenBufferInfo(conout, info) !== 0) {
    const pos = (2 | (((info[3] - 10 + 5) & 0xffff) << 16)) >>> 0; // column 3, row 6 of the grid
    const buf = new Uint16Array(1);
    const len = new Uint32Array(1);
    if (k32.symbols.ReadConsoleOutputCharacterW(conout, buf, 1, pos, len) !== 0 && len[0] > 0) {
      c = String.fromCharCode(buf[0]);
    }
  }
  k32.close();
}

console.log("Character at column 3, row 6 = " + c);
