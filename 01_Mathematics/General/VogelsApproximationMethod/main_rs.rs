---
[dependencies]
---
// Rosetta Code: Vogel's approximation method - https://rosettacode.org/wiki/Vogel's_approximation_method
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D5): next_cell picks the other line when the penalties differ, as the Rosetta Code solutions do (it picked the larger penalty, which gave a different allocation costing 3130).
fn main() {
    // Input Data
    let mut supply = vec![50, 60, 50, 50];
    let mut demand = vec![30, 20, 70, 30, 60];

    let costs = vec![
        vec![16, 16, 13, 22, 17],
        vec![14, 14, 13, 19, 15],
        vec![19, 19, 20, 23, 50],
        vec![50, 12, 50, 15, 11],
    ];

    let n_rows = supply.len();
    let n_cols = demand.len();

    let mut row_done = vec![false; n_rows];
    let mut col_done = vec![false; n_cols];
    let mut results = vec![vec![0; n_cols]; n_rows];

    let mut supply_left: i32 = supply.iter().sum();
    let mut total_cost = 0;

    while supply_left > 0 {
        // Find the best cell using Vogel's logic
        let (r, c, _mc, _md) = next_cell(n_rows, n_cols, &row_done, &col_done, &costs);

        let q = std::cmp::min(demand[c], supply[r]);

        demand[c] -= q;
        if demand[c] == 0 {
            col_done[c] = true;
        }

        supply[r] -= q;
        if supply[r] == 0 {
            row_done[r] = true;
        }

        results[r][c] = q;
        supply_left -= q;
        total_cost += q * costs[r][c];
    }

    // Output formatting
    println!("    A   B   C   D   E");
    for (i, row) in results.iter().enumerate() {
        let label = (b'W' + i as u8) as char;
        print!("{}", label);
        for item in row {
            print!("  {:2}", item);
        }
        println!();
    }
    println!("\nTotal Cost = {}", total_cost);
}

/// Determines the penalty for rows or columns
fn diff(
    idx: usize,
    len: usize,
    is_row: bool,
    row_done: &[bool],
    col_done: &[bool],
    costs: &[Vec<i32>],
) -> (i32, i32, i32) {
    let mut min1 = i32::MAX;
    let mut min2 = i32::MAX;
    let mut min_p = 0;

    for i in 0..len {
        let done = if is_row { col_done[i] } else { row_done[i] };
        if done {
            continue;
        }

        let c = if is_row { costs[idx][i] } else { costs[i][idx] };

        if c < min1 {
            min2 = min1;
            min1 = c;
            min_p = i as i32;
        } else if c < min2 {
            min2 = c;
        }
    }

    let penalty = if min2 == i32::MAX { 0 } else { min2 - min1 };
    (penalty, min1, min_p)
}

/// Identifies the next cell to allocate based on maximum penalty
fn max_penalty(
    len1: usize,
    len2: usize,
    is_row: bool,
    row_done: &[bool],
    col_done: &[bool],
    costs: &[Vec<i32>],
) -> (usize, usize, i32, i32) {
    let mut md = i32::MIN; // max difference
    let mut pc = 0; // pos of min cost
    let mut pm = 0; // pos of max diff
    let mut mc = 0; // min cost

    for i in 0..len1 {
        let done = if is_row { row_done[i] } else { col_done[i] };
        if done {
            continue;
        }

        let (penalty, min_cost, min_pos) = diff(i, len2, is_row, row_done, col_done, costs);

        if penalty > md {
            md = penalty;
            pm = i;
            mc = min_cost;
            pc = min_pos as usize;
        }
    }

    if is_row {
        (pm, pc, mc, md)
    } else {
        (pc, pm, mc, md)
    }
}

fn next_cell(
    n_rows: usize,
    n_cols: usize,
    row_done: &[bool],
    col_done: &[bool],
    costs: &[Vec<i32>],
) -> (usize, usize, i32, i32) {
    let res1 = max_penalty(n_rows, n_cols, true, row_done, col_done, costs);
    let res2 = max_penalty(n_cols, n_rows, false, row_done, col_done, costs);

    // VAM selection logic: choose highest penalty (md is index 3)
    if res1.3 == res2.3 {
        if res1.2 < res2.2 {
            res1
        } else {
            res2
        }
    } else {
        if res1.3 > res2.3 {
            res2
        } else {
            res1
        }
    }
}
