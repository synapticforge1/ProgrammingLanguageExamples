// Rosetta Code: Two's complement - https://rosettacode.org/wiki/Two's_complement
// Based on the Rosetta Code JavaScript solution (GFDL 1.3: ~x + 1), adapted to the shared test data (32-bit patterns for seven values; `>>> 0` shows the unsigned bits, `| 0` folds back to a signed 32-bit value). See ATTRIBUTION.md.
function bits(x: number): string {
  return (x >>> 0).toString(2).padStart(32, "0");
}

for (const n of [0, 1, -1, 42, -42, 2147483647, -2147483648]) {
  const plusOne = (~n + 1) | 0;
  console.log(`n=${n} bits=${bits(n)} flipped=${bits(~n)} plus_one=${bits(plusOne)} result=${plusOne}`);
}
