// Rosetta Code: Soundex - https://rosettacode.org/wiki/Soundex
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// soundex.ts

function getCode(c: string): string {
  const codeMap: Record<string, string> = {
    'B': "1", 'F': "1", 'P': "1", 'V': "1",
    'C': "2", 'G': "2", 'J': "2", 'K': "2", 'Q': "2", 'S': "2", 'X': "2", 'Z': "2",
    'D': "3", 'T': "3",
    'L': "4",
    'M': "5", 'N': "5",
    'R': "6",
    'H': "-", 'W': "-"
  };
  return codeMap[c.toUpperCase()] || "";
}

function soundex(s: string): string {
  if (!s) return "";
  
  const result: string[] = [s[0].toUpperCase()];
  let prev = getCode(result[0]);
  let count = 1;

  for (let i = 1; i < s.length; i++) {
    if (count === 4) break;
    const curr = getCode(s[i].toUpperCase());
    
    if (curr && curr !== "-" && curr !== prev) {
      result.push(curr);
      count++;
    }
    if (curr !== "-") {
      prev = curr;
    }
  }

  return result.join("").padEnd(4, "0").substring(0, 4);
}

function main() {
  const pairs: [string, string][] = [
    ["Ashcraft", "A261"], ["Ashcroft", "A261"], ["Gauss", "G200"],
    ["Ghosh", "G200"], ["Hilbert", "H416"], ["Heilbronn", "H416"],
    ["Lee", "L000"], ["Lloyd", "L300"], ["Moses", "M220"],
    ["Pfister", "P236"], ["Robert", "R163"], ["Rupert", "R163"],
    ["Rubin", "R150"], ["Tymczak", "T522"], ["Soundex", "S532"],
    ["Example", "E251"]
  ];

  for (const [name, code] of pairs) {
    const result = soundex(name);
    // Emulating Python's f"{name:<9} -> {code} -> {soundex(name) == code}"
    const paddedName = name.padEnd(9, " ");
    console.log(`${paddedName} -> ${code} -> ${result === code}`);
  }
}

main();