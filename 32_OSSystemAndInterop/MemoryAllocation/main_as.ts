// 
// Transliterated from main_c.c (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Raw heap blocks through heap.alloc / heap.realloc / heap.free (the runtime's allocator) and load/store.
function sum(p: usize, n: i32): i32 {
  let s: i32 = 0;
  for (let i = 0; i < n; i++) s += load<i32>(p + (<usize>i << 2));
  return s;
}

let ints: usize = heap.alloc(10 * 4);
for (let i = 0; i < 10; i++) store<i32>(ints + (<usize>i << 2), i * i);
console.log("heap: 10 ints filled with i*i, sum = " + sum(ints, 10).toString());

ints = heap.realloc(ints, 11 * 4); // like realloc
store<i32>(ints + 40, 100);
console.log("heap: grown to 11 ints, last = " + load<i32>(ints + 40).toString() + ", sum = " + sum(ints, 11).toString());

const zeroed: usize = heap.alloc(10 * 4);
memory.fill(zeroed, 0, 10 * 4);
console.log("heap: zeroed 10 ints, sum = " + sum(zeroed, 10).toString());

// AssemblyScript has no stack arrays; locals are the only stack memory, so this sums in a local
let s: i32 = 0;
for (let i = 0; i < 10; i++) s += i * 3;
console.log("stack: 10 ints filled with i*3, sum = " + s.toString());

heap.free(ints);
heap.free(zeroed);
console.log("released");
