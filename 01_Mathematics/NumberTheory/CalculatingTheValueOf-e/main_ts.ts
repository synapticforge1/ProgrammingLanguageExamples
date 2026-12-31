// Rosetta Code: Calculating the value of e - https://rosettacode.org/wiki/Calculating_the_value_of_e
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the output follows main_py.py (the standard, D5): only the "Computed e" and "Real e" lines. Changed (D74): both values are rounded to 14 significant digits (fmt), because the last digits depend on the algorithm and the language.
// 14 significant digits (D74), shortest form like Python's repr (these values are never exact ties)
function fmt(x: number): string {
  return String(Number(x.toPrecision(14)));
}

(function main() {
  let e0: number = 0;
  let e: number = 2;
  let n: number = 0;
  let fact: number = 1;
  while (e - e0 > 1e-15) {
    e0 = e;
    n += 1;
    fact *= 2 * n * (2 * n + 1);
    e += (2.0 * n + 2) / fact;
  }
  console.log(`Computed e = ${fmt(e)}`);
  console.log(`Real e = ${fmt(Math.E)}`);
})();
