// Rosetta Code: Order two numerical lists - https://rosettacode.org/wiki/Order_two_numerical_lists
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function compareLists(list1: i32[], list2: i32[]): i32 {
  for (let i = 0; i < list1.length; i++) {
    if (list2.length == i) return 1;
    if (list1[i] < list2[i]) return -1;
    if (list1[i] > list2[i]) return 1;
  }
  return list1.length == list2.length ? 0 : -1;
}

const lists: i32[][] = [
  [1, 2, 3, 4, 5],
  [1, 2, 1, 5, 2, 2],
  [1, 2, 1, 5, 2],
  [1, 2, 1, 5, 2],
  [1, 2, 1, 3, 2],
  [1, 2, 0, 4, 4, 0, 0, 0],
  [1, 2, 0, 4, 4, 1, 0, 0],
];

for (let i = 0; i < lists.length; i++) {
  console.log("list" + (i + 1).toString() + " : [" + lists[i].join(", ") + "]");
}
console.log("");
for (let i = 0; i < lists.length - 1; i++) {
  const isGreater = compareLists(lists[i], lists[i + 1]) > 0;
  console.log("list" + (i + 1).toString() + " > list" + (i + 2).toString() + " = " + (isGreater ? "True" : "False"));
}
