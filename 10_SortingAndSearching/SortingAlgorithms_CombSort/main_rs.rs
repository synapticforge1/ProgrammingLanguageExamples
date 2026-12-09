// Rosetta Code: Sorting algorithms/Comb sort - https://rosettacode.org/wiki/Sorting_algorithms/Comb_sort
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fn comb_sort<T: PartialOrd>(a: &mut [T]) {
    let len = a.len();
    let mut gap = len;
    let mut swapped = true;
    while gap > 1 || swapped {
        gap = (4 * gap) / 5;
        if gap < 1 {
            gap = 1;
        }
        let mut i = 0;
        swapped = false;
        while i + gap < len {
            if a[i] > a[i + gap] {
                a.swap(i, i + gap);
                swapped = true;
            }
            i += 1;
        }
    }
}

fn sort_array(a: &mut [i32]) {
    comb_sort(a);
}

fn show(a: &[i32]) {
    let s: Vec<String> = a.iter().map(|v| v.to_string()).collect();
    println!("{}", s.join(" "));
}

fn main() {
    let mut a = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
    show(&a);
    sort_array(&mut a);
    show(&a);
}
