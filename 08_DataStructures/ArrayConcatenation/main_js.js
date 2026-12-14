// Rosetta Code: Array concatenation - https://rosettacode.org/wiki/Array_concatenation
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
var a = [1, 2, 3, 4, 5],
    b = [6, 6, 6, 6, 6],
    c = a.concat(b);
console.log("[" + a.join(", ") + "] ~ [" + b.join(", ") + "] => [" + c.join(", ") + "]");
