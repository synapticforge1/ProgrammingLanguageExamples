---
[dependencies]
rand = "0.8.5"
---
use rand::Rng; // requires: rand = "0.8"

/// Selects one element from an iterator with uniform probability 1/n.
fn one_of_n<I, T>(lines: I) -> Option<T>
where
    I: IntoIterator<Item = T>,
{
    let mut choice = None;
    let mut rng = rand::thread_rng();

    for (i, line) in lines.into_iter().enumerate() {
        // randrange(i + 1) == 0 is equivalent to gen_range(0..=i) == 0
        if rng.gen_range(0..=i) == 0 {
            choice = Some(line);
        }
    }
    choice
}

/// Tests the distribution of the one_of_n selection.
fn one_of_n_test(n: usize, trials: usize) -> Vec<usize> {
    let mut bins = vec![0; n];
    if n > 0 {
        for _ in 0..trials {
            if let Some(selected) = one_of_n(0..n) {
                bins[selected] += 1;
            }
        }
    }
    bins
}

fn main() {
    let n = 10;
    let trials = 1_000_000;
    let results = one_of_n_test(n, trials);

    println!("{:?}", results);
}
