// Rosetta Code: Strip a set of characters from a string - https://rosettacode.org/wiki/Strip_a_set_of_characters_from_a_string
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function stripChars(s: string, r: string): string {
  let out = "";
  for (let i = 0; i < s.length; i++) {
    const c = s.charAt(i);
    if (!r.includes(c)) out += c;
  }
  return out;
}

console.log(stripChars("She was a soul stripper. She took my heart!", "aei"));
