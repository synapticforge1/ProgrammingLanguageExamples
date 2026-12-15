// Rosetta Code: Strip control codes and extended characters from a string - https://rosettacode.org/wiki/Strip_control_codes_and_extended_characters_from_a_string
// Transliterated from main_py.py (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D50): prints both task results, controls stripped and then controls and extended characters stripped (was: only the combined result).
const strippedCtl = (s: string): string =>
    [...s].filter((c) => c.charCodeAt(0) > 31 && c.charCodeAt(0) != 127).join("");
const stripped = (s: string): string =>
    [...s].filter((c) => 31 < c.charCodeAt(0) && c.charCodeAt(0) < 127).join("");

console.log(strippedCtl("\ba\x00b\n\rc\fd\xc3"));
console.log(stripped("\ba\x00b\n\rc\fd\xc3"));
