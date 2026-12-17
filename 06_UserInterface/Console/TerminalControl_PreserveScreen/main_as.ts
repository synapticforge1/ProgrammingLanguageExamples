// Rosetta Code: Terminal control/Preserve screen - https://rosettacode.org/wiki/Terminal_control/Preserve_screen
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
process.stdout.write("\x1b[?1049h\x1b[H\n");
process.stdout.write("Alternate buffer!\n");

for (let i: i32 = 5; i > 0; i--) {
  process.stdout.write("Going back in: " + i.toString() + "\n");
}

process.stdout.write("\x1b[?1049l\n");
