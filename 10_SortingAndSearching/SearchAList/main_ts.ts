// Rosetta Code: Search a list - https://rosettacode.org/wiki/Search_a_list
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D92): main runs directly; import.meta.main needs Node 24.
// main.ts
function main(): void {
  const haystack: string[] = ["Zig", "Zag", "Wally", "Ronald", "Bush", "Krusty", "Charlie", "Bush", "Bozo"];
  const needles: string[] = ["Washington", "Bush"];

  for (const needle of needles) {
    const index: number = haystack.indexOf(needle);
    if (index === -1) {
      console.log(`${needle} is not in haystack`);
    } else {
      console.log(`${index} ${needle}`);
    }
  }
}

main();