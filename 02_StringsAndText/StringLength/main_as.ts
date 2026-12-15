// Rosetta Code: String length - https://rosettacode.org/wiki/String_length
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function codePoints(s: string): i32 {
  let n: i32 = 0;
  for (let i = 0; i < s.length; i++) {
    const c = s.charCodeAt(i);
    if (c < 0xdc00 || c > 0xdfff) n++; // skip the low half of a surrogate pair
  }
  return n;
}

function main(): void {
  const strings: string[] = ["Hello, World!", "møøse", "𝔘𝔫𝔦𝔠𝔬𝔡𝔢"];
  for (let i = 0; i < strings.length; i++) {
    const s = strings[i];
    console.log(`${s}: ${String.UTF8.byteLength(s)} bytes, ${codePoints(s)} characters`);
  }
}

main();
