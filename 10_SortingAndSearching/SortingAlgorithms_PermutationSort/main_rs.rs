// Rosetta Code: Sorting algorithms/Permutation sort - https://rosettacode.org/wiki/Sorting_algorithms/Permutation_sort
// Adapted from the Rosetta Code Rust solution (GFDL 1.3), rewritten for std only (the itertools and num crates are not used, so permutations is defined here) and the shared test data. See ATTRIBUTION.md.

// all permutations of items, in recursive element-removal order (stand-in for itertools' permutations)
fn permutations<T: Clone>(items: &[T]) -> Vec<Vec<T>> {
    if items.len() <= 1 {
        return vec![items.to_vec()];
    }
    let mut out = Vec::new();
    for i in 0..items.len() {
        let mut rest = items.to_vec();
        let head = rest.remove(i);
        for mut p in permutations(&rest) {
            p.insert(0, head.clone());
            out.push(p);
        }
    }
    out
}

fn is_sorted<T>(data: &Vec<T>) -> bool where T: Ord {
    return data.windows(2).all(|pair| pair[0] <= pair[1]);
}

fn permsort<T>(arr: Vec<T>) -> Vec<T> where T: Ord + Clone {
    for perm in permutations(&arr) {
        if is_sorted(&perm) {
            return perm;
        }
    }
    unreachable!("No ordered permutation found");
}

fn join(values: &[i32]) -> String {
    values.iter().map(|v| v.to_string()).collect::<Vec<_>>().join(" ")
}

fn main() {
    let x = [4, 65, 2, -31, 0, 99, 2, 83].to_vec();
    println!("{}", join(&x));
    println!("{}", join(&permsort(x)));
}
