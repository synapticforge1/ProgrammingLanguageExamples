// Rosetta Code: Function composition - https://rosettacode.org/wiki/Function_composition
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
function compose(f, g) {
  return x => f(g(x));
}

// each value rounded to 14 significant digits (D74), an exact tie going to the even digit
// (toPrecision rounds a tie up, so a tie is found from the exact 40-digit expansion and truncated when the 14th digit is even)
function r14(x) {
  const e = x.toExponential(39); // d.ddd...e+n with 40 digits
  const digits = e.slice(0, 1) + e.slice(2, 41);
  if (digits[14] === '5' && /^0*$/.test(digits.slice(15)) && Number(digits[13]) % 2 === 0) {
    return Number(digits[0] + '.' + digits.slice(1, 14) + e.slice(41));
  }
  return Number(x.toPrecision(14));
}

var fs = [
  compose(Math.sin, Math.asin),
  compose(Math.cos, Math.acos),
  compose(x => Math.pow(x, 3), x => Math.pow(x, 1 / 3)),
];
console.log("[" + fs.map(f => String(r14(f(0.5)))).join(", ") + "]");
