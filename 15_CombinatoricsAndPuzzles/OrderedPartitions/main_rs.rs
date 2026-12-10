---
[dependencies]
---
// Rosetta Code: Ordered partitions - https://rosettacode.org/wiki/Ordered_partitions
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn main() {
    let f = partitions;
    let inputs = vec![vec![2, 0, 2], vec![1, 1, 1]];

    // Mimicking the fTable logic from the Python source
    let heading = "Tests of the partitions function:";
    let mut display_rows = Vec::new();

    for xs in &inputs {
        let x_show = format!("\npartitions({:?})", xs);
        let fx_show = f(xs)
            .iter()
            .map(|p| format!("    {:?}", p))
            .collect::<Vec<_>>()
            .join("\n");
        display_rows.push((x_show, fx_show));
    }

    let max_w = display_rows.iter().map(|(x, _)| x.len()).max().unwrap_or(0);

    println!("{}", heading);
    for (x_str, fx_str) in display_rows {
        println!("{:>width$} -> \n\n{}", x_str, fx_str, width = max_w);
    }
}

pub fn partitions(xs: &[usize]) -> Vec<Vec<Vec<usize>>> {
    let n: usize = xs.iter().sum();
    let s: Vec<usize> = (1..=n).collect();

    fn go(s: Vec<usize>, n: usize, ys: &[usize]) -> Vec<Vec<Vec<usize>>> {
        if ys.is_empty() {
            return vec![vec![]];
        }
        let first_y = ys[0];
        let mut result = Vec::new();

        for (l, rest) in choose(&s, n, first_y) {
            for mut r in go(rest, n - first_y, &ys[1..]) {
                let mut current = vec![l.clone()];
                current.append(&mut r);
                result.push(current);
            }
        }
        result
    }
    go(s, n, xs)
}

fn choose(xs: &[usize], n: usize, m: usize) -> Vec<(Vec<usize>, Vec<usize>)> {
    if m == 0 {
        return vec![(vec![], xs.to_vec())];
    }
    if n == m {
        return vec![(xs.to_vec(), vec![])];
    }

    let mut results = Vec::new();
    let first = xs[0];
    let tail = &xs[1..];

    for (mut x, y) in choose(tail, n - 1, m - 1) {
        let mut next_x = vec![first];
        next_x.append(&mut x);
        results.push((next_x, y));
    }
    for (x, mut y) in choose(tail, n - 1, m) {
        let mut next_y = vec![first];
        next_y.append(&mut y);
        results.push((x, next_y));
    }
    results
}
