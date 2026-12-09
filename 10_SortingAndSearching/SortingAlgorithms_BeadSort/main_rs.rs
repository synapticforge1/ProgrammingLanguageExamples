// Rosetta Code: Sorting algorithms/Bead sort - https://rosettacode.org/wiki/Sorting_algorithms/Bead_sort
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fn distribute(dist: usize, list: &mut Vec<usize>) {
    // If dist exceeds current length, extend the vector with zeros
    if dist > list.len() {
        list.resize(dist, 0);
    }

    // Increment each of the first `dist` positions (simulate gravity)
    for i in 0..dist {
        list[i] += 1;
    }
}

fn bead_sort(arr: &[usize]) -> Vec<usize> {
    let mut list = Vec::new();
    let mut list2 = Vec::new();

    for &num in arr {
        distribute(num, &mut list);
    }

    for &count in &list {
        distribute(count, &mut list2);
    }

    list2
}

fn show(a: &[usize]) {
    let s: Vec<String> = a.iter().map(|v| v.to_string()).collect();
    println!("{}", s.join(" "));
}

fn main() {
    let myints = [5, 3, 1, 7, 4, 1, 1, 20];
    show(&myints);
    let mut sorted = bead_sort(&myints);
    // the beads come out in descending order; print them ascending
    sorted.reverse();
    show(&sorted);
}
