// Rosetta Code: Soundex - https://rosettacode.org/wiki/Soundex
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
function soundex(t) {
  t = t.toUpperCase().replace(/[^A-Z]/g, '');
  return (t[0] || '0') + t.replace(/[HW]/g, '')
    .replace(/[BFPV]/g, '1')
    .replace(/[CGJKQSXZ]/g, '2')
    .replace(/[DT]/g, '3')
    .replace(/[L]/g, '4')
    .replace(/[MN]/g, '5')
    .replace(/[R]/g, '6')
    .replace(/(.)\1+/g, '$1')
    .substr(1)
    .replace(/[AEOIUHWY]/g, '')
    .concat('000')
    .substr(0, 3);
}

const pairs = [
  ["Ashcraft", "A261"], ["Ashcroft", "A261"], ["Gauss", "G200"], ["Ghosh", "G200"],
  ["Hilbert", "H416"], ["Heilbronn", "H416"], ["Lee", "L000"], ["Lloyd", "L300"],
  ["Moses", "M220"], ["Pfister", "P236"], ["Robert", "R163"], ["Rupert", "R163"],
  ["Rubin", "R150"], ["Tymczak", "T522"], ["Soundex", "S532"], ["Example", "E251"]
];
for (const [name, code] of pairs) {
  console.log(`${name.padEnd(9)} -> ${code} -> ${soundex(name) === code}`);
}
