// Rosetta Code: Zeckendorf number representation - https://rosettacode.org/wiki/Zeckendorf_number_representation
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fn main() {
    print('Fibonacci digit multipliers: [')
    print_multipliers(1, 1, 20)
    println(']')
    for i := 0; i <= 20; i++ {
        println("${i:3}: ${zeckendorf(i):8b}")
    }
}

// prints the sequence {1, 2, 3,..} from its first member >= n down to 1:
// construct sequence on the way in, print it on the way out.
fn print_multipliers(fib0 int, fib1 int, n int) {
    if fib1 < n {
        print_multipliers(fib1, fib0+fib1, n)
        print(', ')
    }
    print(fib1)
}

fn zeckendorf(n int) int {
    // initial arguments of fib0 = 1 and fib1 = 1 will produce
    // the Fibonacci sequence {1, 2, 3,..} on the stack as successive
    // values of fib1.
    _, set := zr(1, 1, n, 0)
    return set
}

fn zr(fib0 int, fib1 int, n int, bit u32) (int, int) {
    mut set := 0
    mut remaining := 0
    if fib1 > n {
        return n, 0
    }
    // recurse.
    // construct sequence on the way in, construct ZR on the way out.
    remaining, set = zr(fib1, fib0+fib1, n, bit+1)
    if fib1 <= remaining {
        set |= 1 << bit
        remaining -= fib1
    }
    return remaining, set
}
