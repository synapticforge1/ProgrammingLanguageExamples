// Rosetta Code: String comparison - https://rosettacode.org/wiki/String_comparison
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// == and === agree for same-type values; < and > compare strings lexically.
function show(v) {
  return typeof v === "string" ? `'${v}'` : `${v}`;
}

function compare(a, b) {
  console.log();
  if (a < b) console.log(`${show(a)} is strictly less than ${show(b)}`);
  if (a <= b) console.log(`${show(a)} is less than or equal to ${show(b)}`);
  if (a > b) console.log(`${show(a)} is strictly greater than ${show(b)}`);
  if (a >= b) console.log(`${show(a)} is greater than or equal to ${show(b)}`);
  if (a === b) console.log(`${show(a)} is equal to ${show(b)}`);
  if (a !== b) console.log(`${show(a)} is not equal to ${show(b)}`);
}

compare("YUP", "YUP");
compare("BALL", "BELL");
compare("24", "123");
compare(24, 123);
compare(5, 5);
