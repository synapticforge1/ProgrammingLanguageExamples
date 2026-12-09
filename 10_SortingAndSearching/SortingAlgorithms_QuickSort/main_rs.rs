// Rosetta Code: Sorting algorithms/Quicksort - https://rosettacode.org/wiki/Sorting_algorithms/Quicksort
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fn main() {
    let mut numbers = [4, 65, 2, -31, 0, 99, 2, 83, 782, 1];
    println!("{}", numbers.iter().map(|v| v.to_string()).collect::<Vec<_>>().join(" "));

    quick_sort(&mut numbers, &|x,y| x < y);
    println!("{}", numbers.iter().map(|v| v.to_string()).collect::<Vec<_>>().join(" "));
}

fn quick_sort<T,F>(v: &mut [T], f: &F) 
    where F: Fn(&T,&T) -> bool
{
    let len = v.len();
    if len >= 2 {
        let pivot_index = partition(v, f);
        quick_sort(&mut v[0..pivot_index], f);
        quick_sort(&mut v[pivot_index + 1..len], f);
    }
}

fn partition<T,F>(v: &mut [T], f: &F) -> usize 
    where F: Fn(&T,&T) -> bool
{
    let len = v.len();
    let pivot_index = len / 2;
    let last_index = len - 1;

    v.swap(pivot_index, last_index);

    let mut store_index = 0;
    for i in 0..last_index {
        if f(&v[i], &v[last_index]) {
            v.swap(i, store_index);
            store_index += 1;
        }
    }

    v.swap(store_index, len - 1);
    store_index
}
