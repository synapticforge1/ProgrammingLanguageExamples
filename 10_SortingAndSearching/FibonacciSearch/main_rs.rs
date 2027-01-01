// Original example from this collection (not a Rosetta Code task): Fibonacci search
// Transliterated from main_py.py.
fn fibonacci_search(lys: &[i64], val: i64) -> Option<usize> {
    let n = lys.len() as i64;
    let mut fib_m_minus_2 = 0;
    let mut fib_m_minus_1 = 1;
    let mut fib_m = fib_m_minus_1 + fib_m_minus_2;
    while fib_m < n {
        fib_m_minus_2 = fib_m_minus_1;
        fib_m_minus_1 = fib_m;
        fib_m = fib_m_minus_1 + fib_m_minus_2;
    }
    let mut index = -1;
    while fib_m > 1 {
        let i = (index + fib_m_minus_2).min(n - 1);
        let item = lys[i as usize];
        if item < val {
            fib_m = fib_m_minus_1;
            fib_m_minus_1 = fib_m_minus_2;
            fib_m_minus_2 = fib_m - fib_m_minus_1;
            index = i;
        } else if item > val {
            fib_m = fib_m_minus_2;
            fib_m_minus_1 = fib_m_minus_1 - fib_m_minus_2;
            fib_m_minus_2 = fib_m - fib_m_minus_1;
        } else {
            return Some(i as usize);
        }
    }
    let next = (index + 1) as usize;
    if fib_m_minus_1 != 0 && index < n - 1 && lys[next] == val {
        return Some(next);
    }
    None
}

fn show(lys: &[i64], val: i64) {
    match fibonacci_search(lys, val) {
        Some(index) => println!("{val}: index {index}"),
        None => println!("{val}: not in the list"),
    }
}

fn main() {
    let numbers = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11];
    println!("{numbers:?}");
    for val in [6, 1, 11, 0, 12] {
        show(&numbers, val);
    }

    let primes = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31];
    println!("{primes:?}");
    for val in [2, 3, 13, 29, 31, 1, 12, 40] {
        show(&primes, val);
    }
}
