// Rosetta Code: String length - https://rosettacode.org/wiki/String_length
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
for (const s of ["Hello, World!", "møøse", "𝔘𝔫𝔦𝔠𝔬𝔡𝔢"]) {
  const byteLength = new TextEncoder().encode(s).length; // UTF-8 bytes
  const charLength = [...s].length; // code points (s.length counts UTF-16 units)
  console.log(`${s}: ${byteLength} bytes, ${charLength} characters`);
}
