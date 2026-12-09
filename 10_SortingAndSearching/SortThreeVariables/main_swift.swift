// Rosetta Code: Sort three variables - https://rosettacode.org/wiki/Sort_three_variables
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
func varSort<T: Comparable>(_ x: inout T, _ y: inout T, _ z: inout T) {
  let res = [x, y, z].sorted()

  x = res[0]
  y = res[1]
  z = res[2]
}

var x = "lions, tigers, and"
var y = "bears, oh my!"
var z = "(from the \"Wizard of OZ\")"

print("Before: x = \(x); y = \(y); z = \(z)")
varSort(&x, &y, &z)
print("After:  x = \(x); y = \(y); z = \(z)")

var xi = 77444
var yi = -12
var zi = 0

print("Before: x = \(xi); y = \(yi); z = \(zi)")
varSort(&xi, &yi, &zi)
print("After:  x = \(xi); y = \(yi); z = \(zi)")
