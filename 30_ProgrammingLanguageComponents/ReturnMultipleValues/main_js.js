// Rosetta Code: Return multiple values - https://rosettacode.org/wiki/Return_multiple_values
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md. Uses its array destructuring for the return values.
function addsub(x, y) {
  return [x + y, x - y]; // returns array with two values
}

var [sum, difference] = addsub(33, 12);
console.log("33 + 12 = " + sum);
console.log("33 - 12 = " + difference);
