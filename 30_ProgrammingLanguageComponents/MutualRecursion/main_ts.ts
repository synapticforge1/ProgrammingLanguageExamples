// Rosetta Code: Mutual recursion - https://rosettacode.org/wiki/Mutual_recursion
// Transliterated from main_py.py (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function F(n: number): number { return n === 0 ? 1 : n - M(F(n - 1)); }
function M(n: number): number { return n === 0 ? 0 : n - F(M(n - 1)); }

const range: number[] = Array.from({ length: 20 }, (_, i) => i);
console.log("[" + range.map(F).join(", ") + "]");
console.log("[" + range.map(M).join(", ") + "]");
