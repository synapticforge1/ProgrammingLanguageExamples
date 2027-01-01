// Original example from this collection (not a Rosetta Code task): Interpolation search
// Transliterated from main_py.py.

fn interpolation_search(a: &[i64], val: i64) -> Option<usize> {
    // high is signed: it is -1 for an empty list
    let (mut low, mut high) = (0i64, a.len() as i64 - 1);
    while low <= high && val >= a[low as usize] && val <= a[high as usize] {
        let (bottom, top) = (a[low as usize], a[high as usize]);
        if bottom == top {
            return Some(low as usize); // val lies between two equal numbers, so it is that number
        }
        let index = low + ((high - low) as f64 / (top - bottom) as f64 * (val - bottom) as f64) as i64;
        let found = a[index as usize];
        if found == val {
            return Some(index as usize);
        }
        if found < val {
            low = index + 1;
        } else {
            high = index - 1;
        }
    }
    None
}

fn show(a: &[i64], val: i64) {
    match interpolation_search(a, val) {
        Some(index) => println!("{val}: index {index}"),
        None => println!("{val}: not in the list"),
    }
}

fn main() {
    let numbers = [1, 2, 3, 4, 5, 6, 7, 8];
    println!("{numbers:?}");
    for val in [6, 1, 8, 0, 9] {
        show(&numbers, val);
    }

    let primes = [2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31];
    println!("{primes:?}");
    for val in [2, 3, 13, 29, 31, 1, 12, 40] {
        show(&primes, val);
    }

    let single = [4];
    println!("{single:?}");
    show(&single, 4);
}
