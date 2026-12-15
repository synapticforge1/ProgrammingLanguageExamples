// Rosetta Code: Unicode strings - https://rosettacode.org/wiki/Unicode_strings
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function main(): void {
  const u: string = "abcdé";
  // strings are UTF-16: a trailing low surrogate means the last code point is a pair
  let i: i32 = u.length - 1;
  if (i > 0 && u.charCodeAt(i) >= 0xdc00 && u.charCodeAt(i) <= 0xdfff) i--;
  console.log(u.codePointAt(i).toString());
}

main();
