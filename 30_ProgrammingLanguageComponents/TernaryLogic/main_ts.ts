// Rosetta Code: Ternary logic - https://rosettacode.org/wiki/Ternary_logic
// Transliterated from main_py.py (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// A trit is -1 (FALSE), 0 (MAYBE) or 1 (TRUE): and is the minimum, or the maximum, not the negation.
type Trit = -1 | 0 | 1;

const tNot = (a: Trit): Trit => (a === 0 ? 0 : (-a as Trit));
const tAnd = (a: Trit, b: Trit): Trit => (a < b ? a : b);
const tOr = (a: Trit, b: Trit): Trit => (a > b ? a : b);
// exclusive-or: the negation of equivalence (the product)
const tXor = (a: Trit, b: Trit): Trit => tNot((a * b) as Trit);

// the operand form pads TRUE to five columns, as the other languages print it
const pad = (a: Trit): string => (a === 1 ? "TRUE " : a === -1 ? "FALSE" : "MAYBE");
const res = (a: Trit): string => (a === 1 ? "TRUE" : a === -1 ? "FALSE" : "MAYBE");

const values: Trit[] = [-1, 1, 0];

console.log("\nTrit logical inverse, '~'");
for (const a of values) console.log(`  ~${pad(a)} = ${res(tNot(a))}`);

const ops: [string, string, (a: Trit, b: Trit) => Trit][] = [
  ["and", "&", tAnd],
  ["or", "|", tOr],
  ["exclusive-or", "^", tXor],
];
for (const [name, sym, f] of ops) {
  console.log(`\nTrit logical ${name}, '${sym}'`);
  for (const a of values) {
    for (const b of values) console.log(`  ${pad(a)} ${sym} ${pad(b)} = ${res(f(a, b))}`);
  }
}
