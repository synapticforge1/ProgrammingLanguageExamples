// Rosetta Code: Return multiple values - https://rosettacode.org/wiki/Return_multiple_values
// Transliterated from main_py.py (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D17): the file held C code (Ackermann); replaced by a TypeScript version of the task.
function addsub(x: number, y: number): [number, number] {
  return [x + y, x - y];
}

const [sum, difference] = addsub(33, 12);
console.log(`33 + 12 = ${sum}`);
console.log(`33 - 12 = ${difference}`);
