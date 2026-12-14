// Rosetta Code: Soundex - https://rosettacode.org/wiki/Soundex
// Transliterated from main_py.py (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function getCode(c: string): string {
  if (c == "B" || c == "F" || c == "P" || c == "V") return "1";
  if (c == "C" || c == "G" || c == "J" || c == "K" || c == "Q" || c == "S" || c == "X" || c == "Z") return "2";
  if (c == "D" || c == "T") return "3";
  if (c == "L") return "4";
  if (c == "M" || c == "N") return "5";
  if (c == "R") return "6";
  if (c == "H" || c == "W") return "-";
  return "";
}

function soundex(name: string): string {
  const s = name.toUpperCase();
  if (s.length == 0) return "";
  let result = s.charAt(0);
  let prev = getCode(result);
  let count = 1;
  for (let i = 1; i < s.length; i++) {
    if (count == 4) break;
    const curr = getCode(s.charAt(i));
    if (curr != "" && curr != "-" && curr != prev) {
      result += curr;
      count++;
    }
    if (curr != "-") prev = curr;
  }
  return result.padEnd(4, "0").substring(0, 4);
}

const names: string[] = ["Ashcraft", "Ashcroft", "Gauss", "Ghosh", "Hilbert", "Heilbronn", "Lee", "Lloyd",
  "Moses", "Pfister", "Robert", "Rupert", "Rubin", "Tymczak", "Soundex", "Example"];
const codes: string[] = ["A261", "A261", "G200", "G200", "H416", "H416", "L000", "L300",
  "M220", "P236", "R163", "R163", "R150", "T522", "S532", "E251"];
for (let i = 0; i < names.length; i++) {
  console.log(names[i].padEnd(9, " ") + " -> " + codes[i] + " -> " + (soundex(names[i]) == codes[i] ? "true" : "false"));
}
