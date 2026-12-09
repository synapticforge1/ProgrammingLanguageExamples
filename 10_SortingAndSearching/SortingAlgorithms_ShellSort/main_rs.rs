// Rosetta Code: Sorting algorithms/Shell sort - https://rosettacode.org/wiki/Sorting_algorithms/Shell_sort
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fn shell_sort<T: Ord + Copy>(v: &mut [T]) {
    let mut gap = v.len() / 2;
    let len = v.len();
    while gap > 0 {
        for i in gap..len {
            let temp = v[i];
            let mut j = i;
            while j >= gap && v[j - gap] > temp {
                v[j] = v[j - gap];
                j -= gap;
            }
            v[j] = temp;
        }
        gap /= 2;
    }
}

fn join(values: &[i32]) -> String {
    values.iter().map(|v| v.to_string()).collect::<Vec<_>>().join(" ")
}

fn main() {
    let mut numbers = [4i32, 65, 2, -31, 0, 99, 2, 83, 782, 1];
    println!("{}", join(&numbers));
    shell_sort(&mut numbers);
    println!("{}", join(&numbers));
}
