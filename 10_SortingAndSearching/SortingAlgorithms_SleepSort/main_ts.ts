// Rosetta Code: Sorting algorithms/Sleep sort - https://rosettacode.org/wiki/Sorting_algorithms/Sleep_sort
// Transliterated from main_c.c (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// One timer per value: fire after value*50 ms and append the value to the result.
async function sleepSort(a: number[]): Promise<void> {
  const result: number[] = [];
  await Promise.all(a.map((v) => new Promise<void>((resolve) => {
    setTimeout(() => { result.push(v); resolve(); }, v * 50);
  })));
  a.splice(0, a.length, ...result);
}

const a: number[] = [3, 1, 4, 1, 5, 9, 2, 6];
console.log(a.join(" "));
await sleepSort(a);
console.log(a.join(" "));
