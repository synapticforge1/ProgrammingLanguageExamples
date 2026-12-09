// Rosetta Code: Sorting algorithms/Counting sort - https://rosettacode.org/wiki/Sorting_algorithms/Counting_sort
// Adapted from the Rosetta Code Rust solution (GFDL 1.3), updated for a bug in the original (count table sized by data length instead of value range). See ATTRIBUTION.md.
fn counting_sort(data: &mut [i32], min: i32, max: i32) {
    // create and fill counting bucket with 0
    let mut count: Vec<usize> = vec![0; (max - min + 1) as usize];

    for num in data.iter() {
        count[(num - min) as usize] += 1;
    }
    let mut z: usize = 0;
    for i in min..max + 1 {
        while count[(i - min) as usize] > 0 {
            data[z] = i;
            z += 1;
            count[(i - min) as usize] -= 1;
        }
    }
}

fn sort_array(a: &mut [i32]) {
    let min = *a.iter().min().unwrap();
    let max = *a.iter().max().unwrap();
    counting_sort(a, min, max);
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
