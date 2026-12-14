// Rosetta Code: Transliterate English text using the Greek alphabet - https://rosettacode.org/wiki/Transliterate_English_text_using_the_Greek_alphabet
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Two-letter keys come first so "ch" is found before "c" (same order as main_py.py).
const keys: string[] = [
  "ch", "th", "ps", "ph", "Ch", "Th", "Ps", "Ph", "ee", "ck", "rh", "kh", "Kh", "oo",
  "a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "k", "l", "m", "n", "o", "p", "q", "r", "s", "t", "u", "v", "w", "x", "y", "z",
  "D", "F", "G", "J", "L", "P", "Q", "R", "S", "Y", "W", "X", "A", "B", "C", "E", "H", "I", "K", "M", "N", "O", "T", "U", "V", "Z",
];
const vals: string[] = [
  "χ", "θ", "ψ", "φ", "Χ", "Θ", "Ψ", "Φ", "η", "κ", "ρ", "χ", "Χ", "ω",
  "α", "β", "κ", "δ", "ε", "φ", "γ", "η", "ι", "ι", "κ", "λ", "μ", "ν", "ο", "π", "κ", "ρ", "σ", "τ", "υ", "β", "ω", "ξ", "υ", "ζ",
  "Δ", "Φ", "Γ", "Ι", "Λ", "Π", "Κ", "Ρ", "Σ", "Υ", "Ω", "Ξ", "Α", "Β", "Κ", "Ε", "Η", "Ι", "Κ", "Μ", "Ν", "Ο", "Τ", "Υ", "Β", "Ζ",
];

function isLetter(c: i32): bool {
  return (c >= 97 && c <= 122) || (c >= 65 && c <= 90);
}

const english: string =
  "I was looking at some rhododendrons in my back garden,\n" +
  "dressed in my khaki shorts, when the telephone rang.\n" +
  "As I answered it, I cheerfully glimpsed that the July sun\n" +
  "caused a fragment of black pine wax to ooze on the velvet quilt\n" +
  "laying in my patio.";

let out: string = "";
let pos: i32 = 0;
while (pos < english.length) {
  let hit: bool = false;
  for (let i: i32 = 0; i < keys.length; i++) {
    const key: string = keys[i];
    if (english.startsWith(key, pos)) {
      // a final s (not followed by a letter) becomes the final sigma
      const nextIsLetter: bool = pos + 1 < english.length && isLetter(english.charCodeAt(pos + 1));
      out += key == "s" && !nextIsLetter ? "ς" : vals[i];
      pos += key.length;
      hit = true;
      break;
    }
  }
  if (!hit) {
    out += english.charAt(pos);
    pos++;
  }
}
console.log(out);
