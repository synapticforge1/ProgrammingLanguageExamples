// Rosetta Code: Pointers and references - https://rosettacode.org/wiki/Pointers_and_references
// Transliterated from main_java.java (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Cell {
  value: number;
  constructor(value: number) { this.value = value; }
}

function foo(s: string): void { console.log(s); }

const d = new Cell(10);
console.log(d.value);

const b = [foo]; // a function reference in an array
b[0]("foo");

const variable = new Cell(3);
let pointer: Cell | null = variable; // another reference to the same object
console.log(`var = ${variable.value}, *pointer = ${pointer!.value}`);
pointer!.value = 42;
console.log(`after *pointer = 42: var = ${variable.value}`);
const other = new Cell(7);
pointer = other;
console.log(`pointer rebound to other: *pointer = ${pointer!.value}`);

const array = [1, 2, 3, 7];
const offset = 3; // JavaScript has no pointer arithmetic: an index plays the offset
console.log(`element 4 through an array pointer: ${array[offset]}`);

const x = new Cell(0);
const alias = x;
x.value = 5;
console.log(`alias of an object sees the change: ${alias.value}`);

const arr = [1, 2, 3];
const same = arr;
arr[0] = 99;
const copy = arr.slice();
arr[1] = 77;
console.log(`arr = ${arr.join(" ")}, alias = ${same.join(" ")}, copy = ${copy.join(" ")}`);

pointer = null;
console.log(`pointer is null: ${pointer === null}`);
