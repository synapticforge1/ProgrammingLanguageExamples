// Rosetta Code: Substring/Top and tail - https://rosettacode.org/wiki/Substring/Top_and_tail
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function main(): void {
  const words: string[] = ["knights", "socks", "brooms"];
  for (let i = 0; i < words.length; i++) {
    const s = words[i];
    console.log("['" + s.slice(1) + "', '" + s.slice(0, -1) + "', '" + s.slice(1, -1) + "']");
  }
}

main();
