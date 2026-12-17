// Rosetta Code: Terminal control/Unicode output - https://rosettacode.org/wiki/Terminal_control/Unicode_output
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// WASI gives the program no environment (verify runs wasmtime without --env), so this version checks nothing: it only writes the UTF-8 bytes of U+25B3 (D65: output is deterministic under verify).
console.log("\u25b3");
