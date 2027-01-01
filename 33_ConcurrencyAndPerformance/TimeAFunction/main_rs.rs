// Rosetta Code: Time a function - https://rosettacode.org/wiki/Time_a_function
// Adapted from the Rosetta Code Rust solution (GFDL 1.3), timing the shared functions of main_py.py instead of a random busy loop (the rand crate is not needed). See ATTRIBUTION.md.
// Changed (D102): the time is printed in the same form as in the other languages.
use std::hint::black_box;
use std::time::Instant;

const REPS: u32 = 10000;

fn nothing() {}

fn identity(x: i32) -> i32 {
    x
}

fn qsort(l: &[i32]) -> Vec<i32> {
    if l.len() <= 1 {
        return l.to_vec();
    }
    let lt: Vec<i32> = l[1..].iter().copied().filter(|&y| y < l[0]).collect();
    let ge: Vec<i32> = l[1..].iter().copied().filter(|&y| y >= l[0]).collect();
    let mut out = qsort(&lt);
    out.push(l[0]);
    out.extend(qsort(&ge));
    out
}

// time per call of f, measured with Instant as in the Rosetta Code solution (stderr)
fn report<R>(label: &str, mut f: impl FnMut() -> R) {
    let start = Instant::now();
    for _ in 0..REPS {
        black_box(f());
    }
    let micros = start.elapsed().as_secs_f64() * 1e6 / REPS as f64;
    eprintln!("{} takes {:.4} microseconds per call", label, micros);
}

fn main() {
    println!("nothing() -> none");
    report("nothing()", nothing);
    println!("identity(1) -> {}", identity(1));
    report("identity(1)", || identity(black_box(1)));
    println!("pow(2, 30) -> {}", 2i64.pow(30));
    report("pow(2, 30)", || 2f64.powi(black_box(30)) as i64);
    for n in 0..10 {
        let list: Vec<i32> = (0..n).collect();
        println!("qsort(range({})) -> {:?}", n, qsort(&list));
        report(&format!("qsort(range({}))", n), || qsort(black_box(&list)));
    }
}
