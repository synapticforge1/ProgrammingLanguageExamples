// Rosetta Code: Parallel calculations - https://rosettacode.org/wiki/Parallel_calculations
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Single-threaded (WASI has no threads): the six lowest-factor searches run one after another, with the same output.

const numbers: StaticArray<u64> = [
  112272537195293, 112582718962171, 112272537095293,
  115280098190773, 115797840077099, 1099726829285419,
];

function lowestFactor(n: u64, start: u64): u64 {
  if (n % 2 == 0) return 2;
  const searchMax: u64 = <u64>Math.sqrt(<f64>n) + 1;
  for (let i: u64 = start; i < searchMax; i += 2) {
    if (n % i == 0) return i;
  }
  return n;
}

const count = numbers.length;
const lowest = new StaticArray<u64>(count);
for (let i = 0; i < count; i++) lowest[i] = lowestFactor(numbers[i], 3);

console.log("For these numbers:");
for (let i = 0; i < count; i++) console.log(numbers[i].toString());

let best = 0;
for (let i = 1; i < count; i++) {
  if (lowest[i] > lowest[best] || (lowest[i] == lowest[best] && numbers[i] > numbers[best])) best = i;
}

let n: u64 = numbers[best];
let low: u64 = lowest[best];
let list = "";
let first = true;
while (n > 1) {
  if (!first) list += ", ";
  first = false;
  list += low.toString();
  n /= low;
  low = lowestFactor(n, low > 3 ? low : 3);
}
console.log("The one with the largest minimum prime factor is " + numbers[best].toString() + ":");
console.log("All its prime factors in order are: [" + list + "]");
