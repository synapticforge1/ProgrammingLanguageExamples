---
[dependencies]
---
// Rosetta Code: Matrix chain multiplication - https://rosettacode.org/wiki/Matrix_chain_multiplication
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D5): added the dynamic programme (as the Rosetta Code C solution) and its printing for the task's three lists, so the program solves the task and matches main_py.py.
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

fn chain_order(dims: &[i32]) -> (i32, Vec<Vec<usize>>) {
    let n = dims.len() - 1;
    let mut m = vec![vec![0i32; n]; n];
    let mut s = vec![vec![0usize; n]; n];
    for len in 1..n {
        for i in 0..n - len {
            let j = i + len;
            m[i][j] = i32::MAX;
            for k in i..j {
                let cost = m[i][k] + m[k + 1][j] + dims[i] * dims[k + 1] * dims[j + 1];
                if cost < m[i][j] {
                    m[i][j] = cost;
                    s[i][j] = k;
                }
            }
        }
    }
    (m[0][n - 1], s)
}

fn order(s: &Vec<Vec<usize>>, i: usize, j: usize) -> String {
    if i == j {
        ((i as u8 + 65) as char).to_string()
    } else {
        format!("({}{})", order(s, i, s[i][j]), order(s, s[i][j] + 1, j))
    }
}

fn main() {
    for u in parens(4) {
        println!("{:?}", u);
    }
    println!();
    let lists: Vec<Vec<i32>> = vec![
        vec![5, 6, 3, 1],
        vec![1, 5, 25, 30, 100, 70, 2, 1, 100, 250, 1, 1000, 2],
        vec![1000, 1, 500, 12, 1, 700, 2500, 3, 2, 5, 14, 10],
    ];
    for dims in &lists {
        let (cost, s) = chain_order(dims);
        println!("Dims  : {:?}", dims);
        println!("Order : {}", order(&s, 0, dims.len() - 2));
        println!("Cost  : {}", cost);
        println!();
    }
}
