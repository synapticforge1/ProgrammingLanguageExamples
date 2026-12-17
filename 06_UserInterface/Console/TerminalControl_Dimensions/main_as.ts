// Rosetta Code: Terminal control/Dimensions - https://rosettacode.org/wiki/Terminal_control/Dimensions
// Transliterated from main_py.py (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// WASI preview 1 has no call that returns the terminal size, so this prints only the fallback 80 x 25 (D65, D63).
const columns: i32 = 80;
const rows: i32 = 25;
console.log("(" + columns.toString() + ", " + rows.toString() + ")");
