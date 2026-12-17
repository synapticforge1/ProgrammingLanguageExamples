// Rosetta Code: Return multiple values - https://rosettacode.org/wiki/Return_multiple_values
// Transliterated from main_c.c (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md. AssemblyScript has no tuples, so a small class holds the two values.
class Result {
  constructor(public sum: i32, public difference: i32) {}
}

function addsub(x: i32, y: i32): Result {
  return new Result(x + y, x - y);
}

const r = addsub(33, 12);
console.log("33 + 12 = " + r.sum.toString());
console.log("33 - 12 = " + r.difference.toString());
