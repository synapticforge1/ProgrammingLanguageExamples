use std::collections::HashMap;
use std::iter::{repeat_with, successors};

fn log10(n: f64) -> f64 {
    n.log10()
}

fn fib() -> impl Iterator<Item = u64> {
    successors(Some((1, 1)), |&(a, b)| Some((b, a + b))).map(|(a, _)| a)
}

fn power_of_threes() -> impl Iterator<Item = u64> {
    (0..).map(|k| 3u64.pow(k))
}

fn heads<I>(s: I) -> impl Iterator<Item = u32>
where
    I: Iterator<Item = u64>,
{
    s.map(|a| a.to_string().chars().next().unwrap().to_digit(10).unwrap())
}

fn show_dist(title: &str, s: impl Iterator<Item = u32>) {
    let mut c = HashMap::new();
    let mut size = 0;
    for a in s {
        *c.entry(a).or_insert(0) += 1;
        size += 1;
    }
    let expected: Vec<f64> = (1..10).map(|d| log10(1.0 + 1.0 / d as f64)).collect();
    println!("\n{} Benford's deviation", title);
    for d in 1..10 {
        let r = *c.get(&d).unwrap_or(&0) as f64 / size as f64;
        let e = expected[(d - 1) as usize];
        println!("{:5.1}% {:5.1}%  {:5.1}%", r * 100.0, e * 100.0, (r - e).abs() * 100.0);
    }
}

fn rand1000() -> impl Iterator<Item = u32> {
    repeat_with(|| rand::random::<u32>() % 9999 + 1)
}

fn main() {
    use std::iter::Iterator;
    show_dist("fibbed", heads(fib()).take(1000));
    show_dist("threes", heads(power_of_threes()).take(1000));
    show_dist("random", heads(rand1000()).take(10000));
}


