// Rosetta Code: Sudan function - https://rosettacode.org/wiki/Sudan_function
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
func F(n: Int,x: Int,y: Int) -> Int {
  if n == 0 {
    return x + y
  }

  else if y == 0 {
    return x
  }

    return F(n: n - 1, x: F(n: n, x: x, y: y - 1), y: F(n: n, x: x, y: y - 1) + y)
}

print("F(1,3,3) =  " + String(F(n: 1,x: 3,y: 3)))
