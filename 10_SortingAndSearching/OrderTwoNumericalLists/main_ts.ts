// Rosetta Code: Order two numerical lists - https://rosettacode.org/wiki/Order_two_numerical_lists
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// main.ts
function compareLists<T extends number>(list1: T[], list2: T[]): number {
  for (let i = 0; i < list1.length; i++) {
    if (list2.length === i) return 1;
    if (list1[i] < list2[i]) return -1;
    if (list1[i] > list2[i]) return 1;
  }
  return list1.length === list2.length ? 0 : -1;
}

function main() {
  const lists: number[][] = [
    [1, 2, 3, 4, 5],
    [1, 2, 1, 5, 2, 2],
    [1, 2, 1, 5, 2],
    [1, 2, 1, 5, 2],
    [1, 2, 1, 3, 2],
    [1, 2, 0, 4, 4, 0, 0, 0],
    [1, 2, 0, 4, 4, 1, 0, 0],
  ];

  // Formatting the array string with spaces to match Python's [1, 2, 3...]
  lists.forEach((lst, i) => {
    console.log(`list${i + 1} : [${lst.join(", ")}]`);
  });
  console.log("");

  for (let i = 0; i < lists.length - 1; i++) {
    const result = compareLists(lists[i], lists[i + 1]);
    // Updated to print boolean and match Python label format
    const isGreater = result > 0;
    // Capitalize boolean string to match Python (True/False)
    const boolStr = isGreater.toString().charAt(0).toUpperCase() + isGreater.toString().slice(1);
    console.log(`list${i + 1} > list${i + 2} = ${boolStr}`);
  }
}

main();