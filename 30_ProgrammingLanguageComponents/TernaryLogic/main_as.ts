// Rosetta Code: Ternary logic - https://rosettacode.org/wiki/Ternary_logic
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A trit is -1 (FALSE), 0 (MAYBE) or 1 (TRUE): and is the minimum, or the maximum, not the negation.
function tNot(a: i32): i32 { return -a; }
function tAnd(a: i32, b: i32): i32 { return a < b ? a : b; }
function tOr(a: i32, b: i32): i32 { return a > b ? a : b; }
// exclusive-or: the negation of equivalence (the product)
function tXor(a: i32, b: i32): i32 { return -(a * b); }

// the operand form pads TRUE to five columns, as the other languages print it
function pad(a: i32): string { return a == 1 ? "TRUE " : (a == -1 ? "FALSE" : "MAYBE"); }
function res(a: i32): string { return a == 1 ? "TRUE" : (a == -1 ? "FALSE" : "MAYBE"); }

// AssemblyScript has no closures over locals; the operation is chosen by number
function apply(op: i32, a: i32, b: i32): i32 {
  return op == 0 ? tAnd(a, b) : (op == 1 ? tOr(a, b) : tXor(a, b));
}

const values: Array<i32> = [-1, 1, 0];
const names: Array<string> = ["and", "or", "exclusive-or"];
const syms: Array<string> = ["&", "|", "^"];

console.log("");
console.log("Trit logical inverse, '~'");
for (let i = 0; i < 3; i++) {
  console.log("  ~" + pad(values[i]) + " = " + res(tNot(values[i])));
}
for (let op = 0; op < 3; op++) {
  console.log("");
  console.log("Trit logical " + names[op] + ", '" + syms[op] + "'");
  for (let i = 0; i < 3; i++) {
    for (let j = 0; j < 3; j++) {
      console.log("  " + pad(values[i]) + " " + syms[op] + " " + pad(values[j]) + " = " + res(apply(op, values[i], values[j])));
    }
  }
}
