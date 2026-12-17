// Rosetta Code: Pointers and references - https://rosettacode.org/wiki/Pointers_and_references
// Transliterated from main_c.c (Rosetta Code has no AssemblyScript solution). Raw pointers are usize addresses into linear memory (load/store); the program prints values, never addresses. Task text: GFDL 1.3. See ATTRIBUTION.md.
class Cell {
  value: i32 = 0;
}

function foo(s: string): void {
  console.log(s);
}

function join(v: Array<i32>): string {
  return v[0].toString() + " " + v[1].toString() + " " + v[2].toString();
}

const d = new Cell();
d.value = 10;
console.log(d.value.toString());

const b: Array<(s: string) => void> = [foo]; // a function reference in an array
b[0]("foo");

let v = heap.alloc(4); // int var
let other = heap.alloc(4);
store<i32>(v, 3);
store<i32>(other, 7);
let pointer: usize = v;
console.log("var = " + load<i32>(v).toString() + ", *pointer = " + load<i32>(pointer).toString());
store<i32>(pointer, 42);
console.log("after *pointer = 42: var = " + load<i32>(v).toString());
pointer = other;
console.log("pointer rebound to other: *pointer = " + load<i32>(pointer).toString());

const array = new StaticArray<i32>(4);
array[0] = 1; array[1] = 2; array[2] = 3; array[3] = 7;
pointer = changetype<usize>(array);
console.log("element 4 through an array pointer: " + load<i32>(pointer + 12).toString());

const x = new Cell();
const alias = x;
x.value = 5;
console.log("alias of an object sees the change: " + alias.value.toString());

const arr: Array<i32> = [1, 2, 3];
const same = arr;
arr[0] = 99;
const copy = arr.slice();
arr[1] = 77;
console.log("arr = " + join(arr) + ", alias = " + join(same) + ", copy = " + join(copy));

pointer = 0;
console.log("pointer is null: " + (pointer == 0 ? "true" : "false"));
heap.free(v);
heap.free(other);
