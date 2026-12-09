// Rosetta Code: Binary search - https://rosettacode.org/wiki/Binary_search
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fn binary_search<T:PartialOrd>(searchvalue: T, v: &[T] ) -> Option<usize> {
    let mut lower = 0 as usize;
    let mut upper = v.len();
    while upper > lower {
        let mid = lower + (upper - lower) / 2;
        if v[mid] == searchvalue {
            return Some(mid);
        } else if searchvalue < v[mid] {
            upper = mid;
        } else {
            lower = mid + 1;
        }
    }
    None
}

// recursive counterpart (not on the Rosetta Code Rust page), same bounds convention
fn binary_search_rec<T: PartialOrd>(searchvalue: T, v: &[T], lower: usize, upper: usize) -> Option<usize> {
    if upper <= lower {
        return None;
    }
    let mid = lower + (upper - lower) / 2;
    if v[mid] == searchvalue {
        Some(mid)
    } else if searchvalue < v[mid] {
        binary_search_rec(searchvalue, v, lower, mid)
    } else {
        binary_search_rec(searchvalue, v, mid + 1, upper)
    }
}

fn report(x: i32, r: Option<usize>) {
    match r {
        Some(i) => println!("{} is at index {}.", x, i),
        None => println!("{} is not found.", x),
    }
}

fn main() {
    let a = [-31, 0, 1, 2, 2, 4, 65, 83, 99, 782];
    report(2, binary_search(2, &a));
    report(782, binary_search(782, &a));
    report(5, binary_search_rec(5, &a, 0, a.len()));
    report(-31, binary_search_rec(-31, &a, 0, a.len()));
}
