// Rosetta Code: Memory allocation - https://rosettacode.org/wiki/Memory_allocation
// Transliterated from main_py.py (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Garbage collected: allocation is new/array creation, and releasing is dropping the last reference (the collector reclaims it later).
const sum = (a: Int32Array): number => a.reduce((s, x) => s + x, 0);

let ints: Int32Array | null = new Int32Array(10); // typed array: zero-filled
for (let i = 0; i < 10; i++) ints![i] = i * i;
console.log("heap: 10 ints filled with i*i, sum = " + sum(ints!));

const bigger = new Int32Array(11); // a new, larger array; the old one becomes garbage
bigger.set(ints);
bigger[10] = 100;
ints = bigger;
console.log("heap: grown to " + ints!.length + " ints, last = " + ints![10] + ", sum = " + sum(ints!));

let zeroed: Int32Array | null = new Int32Array(10);
console.log("heap: zeroed 10 ints, sum = " + sum(zeroed!));

let s = 0; // locals live in the stack frame
for (let i = 0; i < 10; i++) s += i * 3;
console.log("stack: 10 ints filled with i*3, sum = " + s);

ints = null;
zeroed = null; // drop the references
console.log("released");
