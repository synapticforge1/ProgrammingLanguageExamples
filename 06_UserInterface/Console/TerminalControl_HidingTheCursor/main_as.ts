// Rosetta Code: Terminal control/Hiding the cursor - https://rosettacode.org/wiki/Terminal_control/Hiding_the_cursor
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
process.stdout.write("\x1b[?25l\n"); // hide
process.stdout.write("\x1b[?25h\n"); // show
