// Rosetta Code: Order disjoint list items - https://rosettacode.org/wiki/Order_disjoint_list_items
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
function orderDisjointListItems<T>(data: T[], items: T[]): void {
  const itemIndices: number[] = [];
  const uniqueItems = Array.from(new Set(items));

  for (const item of uniqueItems) {
    const itemCount = items.filter((i) => i === item).length;
    let lastPos = -1;
    for (let i = 0; i < itemCount; i++) {
      lastPos = data.indexOf(item, lastPos + 1);
      if (lastPos !== -1) {
        itemIndices.push(lastPos);
      }
    }
  }

  itemIndices.sort((a, b) => a - b);

  for (let i = 0; i < itemIndices.length; i++) {
    data[itemIndices[i]] = items[i];
  }
}

// @ts-ignore
if (import.meta.main) {
  const testCases: [string[], string[]][] = [
    ["the cat sat on the mat".split(" "), "mat cat".split(" ")],
    ["the cat sat on the mat".split(" "), "cat mat".split(" ")],
    ["ABCABCABC".split(""), "CACA".split("")],
    ["ABCABDABE".split(""), "EADA".split("")],
    ["AB".split(""), "B".split("")],
    ["AB".split(""), "BA".split("")],
    ["ABBA".split(""), "BA".split("")],
    ["".split(""), "".split("")],
    ["A".split(""), "A".split("")],
    ["AB".split(""), "".split("")],
    ["ABBA".split(""), "AB".split("")],
    ["ABAB".split(""), "AB".split("")],
    ["ABAB".split(""), "BABA".split("")],
    ["ABCCBA".split(""), "ACAC".split("")],
    ["ABCCBA".split(""), "CACA".split("")],
  ];

  for (let [data, items] of testCases) {
    const dataStr = data.join(" ");
    const itemsStr = items.join(" ");
    
    // Formatting to match: Data M: %-24r Order N: %-9r -> M' %r
    const part1 = `Data M: '${dataStr}'`.padEnd(32);
    const part2 = `Order N: '${itemsStr}'`.padEnd(18);
    
    orderDisjointListItems(data, items);
    console.log(`${part1} ${part2} -> M' '${data.join(" ")}'`);
  }
}