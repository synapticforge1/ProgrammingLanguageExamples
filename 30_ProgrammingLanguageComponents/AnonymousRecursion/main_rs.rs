---
[dependencies]
---
// Rosetta Code: Anonymous recursion - https://rosettacode.org/wiki/Anonymous_recursion
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: prints a missing result as "None" (was "none") so the output matches main_py and the Rosetta Code Rust solution.

fn fib(n: i32) -> Option<i32> {
    fn actual_fib(n: i32) -> i32 {
        if n < 2 {
            n
        } else {
            actual_fib(n - 1) + actual_fib(n - 2)
        }
    }

    if n < 0 {
        None
    } else {
        Some(actual_fib(n))
    }
}

fn main() {
    let ns = [-1, 0, 1, 2, 3, 4, 5, 10];
    for &n in ns.iter() {
        match fib(n) {
            Some(val) => println!("Fib({}) = {}", n, val),
            None => println!("Fib({}) = None", n),
        }
    }
}
