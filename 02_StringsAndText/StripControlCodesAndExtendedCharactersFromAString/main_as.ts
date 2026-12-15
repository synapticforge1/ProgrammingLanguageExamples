// Rosetta Code: Strip control codes and extended characters from a string - https://rosettacode.org/wiki/Strip_control_codes_and_extended_characters_from_a_string
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function stripped(s: string, ext: boolean): string {
  let out = "";
  for (let i = 0; i < s.length; i++) {
    const n = s.charCodeAt(i);
    if (31 < n && (ext ? n < 127 : n != 127)) out += String.fromCharCode(n);
  }
  return out;
}

const s = "\x08a\x00b\n\rc\x0cd\xc3";
console.log(stripped(s, false));
console.log(stripped(s, true));
