// Rosetta Code: Sorting algorithms/Cocktail sort - https://rosettacode.org/wiki/Sorting_algorithms/Cocktail_sort
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fn cocktail_sort<T: PartialOrd>(a: &mut [T]) {
    let len = a.len();
    loop {
        let mut swapped = false;
        let mut i = 0;
        while i + 1 < len {
            if a[i] > a[i + 1] {
                a.swap(i, i + 1);
                swapped = true;
            }
            i += 1;
        }
        if swapped {
            swapped = false;
            i = len - 1;
            while i > 0 {
                if a[i - 1] > a[i] {
                    a.swap(i - 1, i);
                    swapped = true;
                }
                i -= 1;
            }
        }
        if !swapped {
            break;
        }
    }
}

fn sort_array(a: &mut [i32]) {
    cocktail_sort(a);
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
