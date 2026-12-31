// Rosetta Code: Cumulative standard deviation - https://rosettacode.org/wiki/Cumulative_standard_deviation
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: a whole result keeps its ".0", as main_py.py prints it (the standard, D5). Changed (D74): the result is rounded to 14 significant digits (fmt), because the last digits depend on the formula and on fused multiply-add (ARM, RISC-V).
const sdState = {
  sum: 0,
  sum2: 0,
  n: 0
};

function sd(x: number): number {
  sdState.sum += x;
  sdState.sum2 += x * x;
  sdState.n += 1;
  const { sum, sum2, n } = sdState;
  return Math.sqrt(sum2 / n - sum * sum / n / n);
}

// 14 significant digits (D74), shortest form with a ".0" on whole numbers, like Python's repr (the values here are never exact ties)
function fmt(x: number): string {
  const s = String(Number(x.toPrecision(14)));
  return /[.e]/.test(s) ? s : s + ".0";
}

(function main() {
  for (const value of [2, 4, 4, 4, 5, 5, 7, 9]) {
    console.log(`${value}, ${fmt(sd(value))}`);
  }
})();