// Rosetta Code: Terminal control/Unicode output - https://rosettacode.org/wiki/Terminal_control/Unicode_output
// Transliterated from main_py.py (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (placeholder, D17): the file held the Ackermann C code, which is a different task; Checks LC_ALL, LC_CTYPE, then LANG (first one set) for "UTF"; a miss only prints a note on stderr (D65: output is deterministic under verify). Always writes the UTF-8 bytes of U+25B3.
let loc = "";
for (const name of ["LC_ALL", "LC_CTYPE", "LANG"]) {
  const v = Deno.env.get(name);
  if (v) {
    loc = v;
    break;
  }
}
if (!loc.toUpperCase().includes("UTF")) {
  console.error("Unicode support is not announced by the locale.");
}
Deno.stdout.writeSync(new TextEncoder().encode("\u25b3\n"));
