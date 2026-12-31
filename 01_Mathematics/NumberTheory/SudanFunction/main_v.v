// Rosetta Code: Sudan function - https://rosettacode.org/wiki/Sudan_function
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fn sudan(n int, x int, y int) int {
    if n == 0 {
       return x + y
    }
    if y == 0 {
        return x
    }
    return sudan(n-1, sudan(n, x, y-1), sudan(n, x, y-1) + y)
}

fn main() {
    println("F(1,3,3) =  ${sudan(1, 3, 3)}")
}
