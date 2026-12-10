// Rosetta Code: Search a list - https://rosettacode.org/wiki/Search_a_list
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const haystack: string[] = ["Zig", "Zag", "Wally", "Ronald", "Bush", "Krusty", "Charlie", "Bush", "Bozo"];
const needles: string[] = ["Washington", "Bush"];
for (let n = 0; n < needles.length; n++) {
  const needle = needles[n];
  const idx = haystack.indexOf(needle);
  if (idx < 0) console.log(needle + " is not in haystack");
  else console.log(idx.toString() + " " + needle);
}
