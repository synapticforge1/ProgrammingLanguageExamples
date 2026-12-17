// Rosetta Code: Terminal control/Preserve screen - https://rosettacode.org/wiki/Terminal_control/Preserve_screen
// Transliterated from main_py.py (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
console.log("\x1b[?1049h\x1b[H");
console.log("Alternate buffer!");

for (let i = 5; i > 0; i--) {
  console.log("Going back in:", i);
}

console.log("\x1b[?1049l");
