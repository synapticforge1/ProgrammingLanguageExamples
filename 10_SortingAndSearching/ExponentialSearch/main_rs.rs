// Original example from this collection (not a Rosetta Code task): Exponential search
// Transliterated from main_py.py.
fn binary_search(lys: &[i64], val: i64) -> Option<usize> {
    let mut first = 0;
    let mut last = lys.len() as isize - 1;
    let mut index = None;
    while first <= last && index.is_none() {
        let mid = (first + last) / 2;
        let item = lys[mid as usize];
        if item == val {
            index = Some(mid as usize);
        } else if val < item {
            last = mid - 1;
        } else {
            first = mid + 1;
        }
    }
    index
}

fn exponential_search(lys: &[i64], val: i64) -> Option<usize> {
    if lys[0] == val {
        return Some(0);
    }
    let mut index = 1;
    while index < lys.len() && lys[index] <= val {
        index *= 2;
    }
    binary_search(&lys[..index.min(lys.len())], val)
}

fn show(lys: &[i64], val: i64) {
    match exponential_search(lys, val) {
        Some(index) => println!("{val}: index {index}"),
        None => println!("{val}: not in the list"),
    }
}

fn main() {
    let numbers = [1, 2, 3, 4, 5, 6, 7, 8];
    println!("{numbers:?}");
    for val in [3, 1, 8, 0, 9] {
        show(&numbers, val);
    }

    let primes = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31];
    println!("{primes:?}");
    for val in [2, 3, 13, 29, 31, 1, 12, 40] {
        show(&primes, val);
    }
}
