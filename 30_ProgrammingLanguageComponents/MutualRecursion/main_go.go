// Rosetta Code: Mutual recursion - https://rosettacode.org/wiki/Mutual_recursion
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main
import "fmt"

func show(a []int) {
  fmt.Print("[")
  for i, v := range a {
    if i > 0 { fmt.Print(", ") }
    fmt.Print(v)
  }
  fmt.Println("]")
}

func F(n int) int {
  if n == 0 { return 1 }
  return n - M(F(n-1))
}

func M(n int) int {
  if n == 0 { return 0 }
  return n - F(M(n-1))
}

func main() {
  var f, m [20]int
  for i := 0; i < 20; i++ {
    f[i] = F(i)
    m[i] = M(i)
  }
  show(f[:])
  show(m[:])
}
