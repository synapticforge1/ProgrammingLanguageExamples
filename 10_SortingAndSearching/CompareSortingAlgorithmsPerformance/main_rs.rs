// Rosetta Code: Compare sorting algorithms' performance - https://rosettacode.org/wiki/Compare_sorting_algorithms'_performance
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
use std::time::Instant;

fn bubble_sort<T: Ord>(arr: &mut [T]) {
    let mut n = arr.len();
    let mut swapped = true;

    while swapped {
        swapped = false;

        for i in 1..n {
            if arr[i - 1] > arr[i] {
                arr.swap(i - 1, i);
                swapped = true;
            }
        }

        n -= 1;
    }
}

fn insertion_sort<T: Ord>(arr: &mut [T]) {
    for i in 1..arr.len() {
        let mut j = i;
        while j > 0 && arr[j] < arr[j - 1] {
            arr.swap(j, j - 1);
            j -= 1;
        }
    }
}

fn quick_sort<T: Ord + Copy>(arr: &mut [T]) {
    if arr.len() >= 2 {
        let pivot = partition(arr);
        quick_sort(&mut arr[..pivot]);
        quick_sort(&mut arr[pivot..]);
    }
}

/// In order to sort 100,000 integers without overflowing the stack, we use Hoare's partition scheme
/// which moves iterators from both ends of the slice towards the center until they cross.
/// This is especially effective for slicing sequences that are nearly/fully sorted.
fn partition<T: Ord + Copy>(arr: &mut [T]) -> usize {
    let pivot = arr[arr.len() / 2];

    let mut i = 0;
    let mut j = arr.len() - 1;

    loop {
        while arr[i] < pivot {
            i += 1;
        }
        while arr[j] > pivot {
            j -= 1;
        }

        if i >= j {
            return i;
        }

        arr.swap(i, j);
        i += 1;
        j -= 1;
    }
}

/// We are hard-coding the type for this example, since radix sorting on signed integers is a _bit_
/// more complicated than needed here.
fn radix_sort(arr: &mut [u32]) {
    let mut buf = vec![0; arr.len()];
    // Reduce the amount of iterations by finding the max value bit
    let max_bits = u32::BITS - arr.iter().max().unwrap().leading_zeros();

    for bit in 0..max_bits {
        // Manual implementation of partition with only one buffer array
        let mut a = 0;
        let mut b = 0;

        for i in 0..arr.len() {
            if arr[i] >> bit & 1 == 0 {
                arr[a] = arr[i];
                a += 1;
            } else {
                buf[b] = arr[i];
                b += 1;
            }
        }

        arr[a..].copy_from_slice(&buf[..b]);
    }
}

fn shell_sort<T: Ord + Copy>(arr: &mut [T]) {
    // Marcin Ciura's gap sequence
    for gap in [701, 301, 132, 57, 23, 10, 4, 1] {
        for i in gap..arr.len() {
            let temp = arr[i];
            let mut j = i;
            while j >= gap && arr[j - gap] > temp {
                arr[j] = arr[j - gap];
                j -= gap;
            }
            arr[j] = temp;
        }
    }
}

const ALGOS: [(&'static str, fn(&mut [u32])); 5] = [
    ("Bubble", bubble_sort),
    ("Insert", insertion_sort),
    ("Quick", quick_sort),
    ("Radix", radix_sort),
    ("Shell", shell_sort),
];

fn ones(len: u32) -> Vec<u32> {
    vec![1; len as usize]
}

fn sequence(len: u32) -> Vec<u32> {
    (1..=len).collect()
}

// Fixed-seed LCG instead of rand::seq::SliceRandom so every language produces the same sequence
fn random(len: u32) -> Vec<u32> {
    let mut state: u32 = 12345;
    (0..len)
        .map(|_| {
            state = state.wrapping_mul(1103515245).wrapping_add(12345) & 0x7fff_ffff;
            1 + (state >> 8) % (10 * len)
        })
        .collect()
}

fn main() {
    let titles = ["All Ones", "Ascending", "Random"];
    for n in [1u32, 10, 100, 300] {
        let seqs = [ones(n), sequence(n), random(n)];
        for (i, seq) in seqs.iter().enumerate() {
            for (algo_name, algo) in ALGOS {
                let mut a = seq.clone();
                let start = Instant::now();
                algo(&mut a);
                let micros = start.elapsed().as_micros();
                let ok = a.is_sorted();
                let sum: u64 = a.iter().map(|&v| v as u64).sum();
                println!("{} {} n={} sorted={} sum={}", titles[i], algo_name, n, ok, sum);
                eprintln!("time {} {} n={}: {} us", titles[i], algo_name, n, micros);
            }
        }
    }
}
