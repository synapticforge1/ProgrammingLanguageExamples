// Rosetta Code: Thue-Morse - https://rosettacode.org/wiki/Thue-Morse
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
let m: string = "0";
console.log(m);

for (let i = 0; i < 6; i++) {
  const m0 = m;
  
  // Flip bits: '0' becomes '1', '1' becomes '0'
  const flipped = m.split('')
    .map(char => char === '0' ? '1' : '0')
    .join('');
    
  m = m0 + flipped;
  console.log(m);
}
