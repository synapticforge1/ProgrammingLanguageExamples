// Original example from this collection (not a Rosetta Code task): Jump search
// Transliterated from main_py.py.

fn jump_search(a: &[i64], val: i64) -> Option<usize> {
    let length = a.len();
    let jump = (length as f64).sqrt() as usize;
    let (mut left, mut right) = (0, 0);
    while left < length && a[left] <= val {
        right = (length - 1).min(left + jump);
        if a[left] <= val && a[right] >= val {
            break;
        }
        left += jump;
    }
    if left >= length || a[left] > val {
        return None;
    }
    right = right.min(length - 1);
    let mut i = left;
    while i <= right && a[i] <= val {
        if a[i] == val {
            return Some(i);
        }
        i += 1;
    }
    None
}

fn show(a: &[i64], val: i64) {
    match jump_search(a, val) {
        Some(index) => println!("{val}: index {index}"),
        None => println!("{val}: not in the list"),
    }
}

fn main() {
    let numbers = [1, 2, 3, 4, 5, 6, 7, 8, 9];
    println!("{numbers:?}");
    for val in [5, 1, 9, 0, 10] {
        show(&numbers, val);
    }

    let primes = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31];
    println!("{primes:?}");
    for val in [2, 3, 13, 29, 31, 1, 12, 40] {
        show(&primes, val);
    }
}
