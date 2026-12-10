// Rosetta Code: Order disjoint list items - https://rosettacode.org/wiki/Order_disjoint_list_items
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function orderDisjointListItems(data: string[], items: string[]): void {
  const itemIndices: i32[] = [];
  const uniqueItems: string[] = [];
  for (let i = 0; i < items.length; i++) {
    if (!uniqueItems.includes(items[i])) uniqueItems.push(items[i]);
  }

  for (let u = 0; u < uniqueItems.length; u++) {
    const item = uniqueItems[u];
    let itemCount = 0;
    for (let i = 0; i < items.length; i++) if (items[i] == item) itemCount++;
    let lastPos: i32 = -1;
    for (let i = 0; i < itemCount; i++) {
      lastPos = data.indexOf(item, lastPos + 1);
      if (lastPos != -1) {
        itemIndices.push(lastPos);
      }
    }
  }

  itemIndices.sort((a: i32, b: i32): i32 => a - b);

  for (let i = 0; i < itemIndices.length; i++) {
    data[itemIndices[i]] = items[i];
  }
}

// whitespace-separated words if the text has a space, else single characters
function toks(s: string): string[] {
  const r: string[] = [];
  if (s.includes(" ")) {
    const parts = s.split(" ");
    for (let i = 0; i < parts.length; i++) if (parts[i].length > 0) r.push(parts[i]);
  } else {
    for (let i = 0; i < s.length; i++) r.push(s.charAt(i));
  }
  return r;
}

const testCases: string[][] = [
  ["the cat sat on the mat", "mat cat"],
  ["the cat sat on the mat", "cat mat"],
  ["ABCABCABC", "CACA"],
  ["ABCABDABE", "EADA"],
  ["AB", "B"],
  ["AB", "BA"],
  ["ABBA", "BA"],
  ["", ""],
  ["A", "A"],
  ["AB", ""],
  ["ABBA", "AB"],
  ["ABAB", "AB"],
  ["ABAB", "BABA"],
  ["ABCCBA", "ACAC"],
  ["ABCCBA", "CACA"],
];

for (let c = 0; c < testCases.length; c++) {
  const data = toks(testCases[c][0]);
  const items = toks(testCases[c][1]);
  const part1 = ("'" + data.join(" ") + "'").padEnd(24);
  const part2 = ("'" + items.join(" ") + "'").padEnd(9);
  orderDisjointListItems(data, items);
  console.log("Data M: " + part1 + " Order N: " + part2 + " -> M' '" + data.join(" ") + "'");
}
