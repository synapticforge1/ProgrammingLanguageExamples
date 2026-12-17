// Rosetta Code: Terminal control/Positional read - https://rosettacode.org/wiki/Terminal_control/Positional_read
// Transliterated from main_c.c (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// WASI preview 1 has no console screen-buffer read, so this has only the D65 fallback: the program's own copy of the grid.
const grid: string[] = [
  "T@4;4G,XIJ", ">C+PE0)RM;", "JEV6B/8E?H", "FSC>41UIGR", "V>41JMXMOW",
  "IY0*KH6M;B", "-6<UL*>DU7", "MZ))<5D:B8", ".@UB/P6UQ)", "<9HYH)<ZJF",
];
for (let i = 0; i < grid.length; i++) {
  console.log(grid[i]);
}

const c = grid[5].charAt(2); // the program's own copy of column 3, row 6
console.log("Character at column 3, row 6 = " + c);
