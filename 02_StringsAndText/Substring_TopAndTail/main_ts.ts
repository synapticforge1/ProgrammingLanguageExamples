// Rosetta Code: Substring/Top and tail - https://rosettacode.org/wiki/Substring/Top_and_tail
// Transliterated from main_js.js (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
for (const s of ["knights", "socks", "brooms"]) {
  console.log("['" + s.slice(1) + "', '"        // strip first character
    + s.slice(0, -1) + "', '"                   // strip last character
    + s.slice(1, -1) + "']");                   // strip both first and last characters
}
