---
[dependencies]
---
use std::fmt;

#[allow(dead_code)]
#[derive(Clone)] // Removed Debug to implement a custom Display instead
enum Parens {
    Single(i32),
    Pair(Box<Parens>, Box<Parens>),
}

// Custom formatter to make the output look like nested arrays/tuples
impl fmt::Debug for Parens {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Parens::Single(val) => write!(f, "{}", val),
            Parens::Pair(left, right) => write!(f, "[{:?}, {:?}]", left, right),
        }
    }
}

fn parens(n: i32) -> Vec<Parens> {
    fn aux(n: i32, k: i32) -> Vec<Parens> {
        let mut results = Vec::new();

        if n == 1 {
            results.push(Parens::Single(k));
        } else if n == 2 {
            results.push(Parens::Pair(
                Box::new(Parens::Single(k)),
                Box::new(Parens::Single(k + 1)),
            ));
        } else {
            for i in 1..n {
                let left_side = aux(i, k);
                let right_side = aux(n - i, k + i);

                for u in &left_side {
                    for v in &right_side {
                        results.push(Parens::Pair(Box::new(u.clone()), Box::new(v.clone())));
                    }
                }
            }
        }
        results
    }
    aux(n, 0)
}

fn main() {
    for u in parens(4) {
        println!("{:?}", u);
    }
}
