// Rosetta Code: Sorting algorithms/Sleep sort - https://rosettacode.org/wiki/Sorting_algorithms/Sleep_sort
// Adapted from the Rosetta Code Rust solution (GFDL 1.3), updated for current Rust (thread::sleep_ms is gone) and the shared test data. See ATTRIBUTION.md.
use std::thread;
use std::time::Duration;

fn sleepsort<I: Iterator<Item = u32>>(nums: I) {
    let threads: Vec<_> = nums
        .map(|n| {
            thread::spawn(move || {
                thread::sleep(Duration::from_millis(n as u64 * 50));
                print!("{} ", n);
            })
        })
        .collect();
    for t in threads {
        t.join().unwrap();
    }
    println!();
}

fn main() {
    let values = [3u32, 1, 4, 1, 5, 9, 2, 6];
    println!("{}", values.iter().map(|v| v.to_string()).collect::<Vec<_>>().join(" "));
    sleepsort(values.into_iter());
}
