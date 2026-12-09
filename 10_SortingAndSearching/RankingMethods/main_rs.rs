---
[dependencies]
---
// Rosetta Code: Ranking methods - https://rosettacode.org/wiki/Ranking_methods
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
#[derive(Debug, Clone)]
struct Entry(i32, &'static str);

fn main() {
    let scores = vec![
        Entry(44, "Solomon"),
        Entry(42, "Jason"),
        Entry(42, "Errol"),
        Entry(41, "Garry"),
        Entry(41, "Bernard"),
        Entry(41, "Barry"),
        Entry(39, "Stephen"),
    ];

    println!("\nScores to be ranked (best first):");
    for entry in &scores {
        println!("        {} {}", entry.0, entry.1);
    }

    let names = ["scRank", "mcRank", "dRank", "oRank", "fRank"];

    for name in names {
        println!("\n{}:", name);
        match name {
            "scRank" => {
                for (rank, entry) in sc_rank(&scores, 1) {
                    println!("  {:3}, [{}, '{}']", rank, entry.0, entry.1);
                }
            }
            "mcRank" => {
                for (rank, entry) in mc_rank(&scores, 1) {
                    println!("  {:3}, [{}, '{}']", rank, entry.0, entry.1);
                }
            }
            "dRank" => {
                for (rank, entry) in d_rank(&scores, 1) {
                    println!("  {:3}, [{}, '{}']", rank, entry.0, entry.1);
                }
            }
            "oRank" => {
                for (rank, entry) in o_rank(&scores, 1) {
                    println!("  {:3}, [{}, '{}']", rank, entry.0, entry.1);
                }
            }
            "fRank" => {
                for (rank, entry) in f_rank(&scores, 1.0) {
                    // Python's print(f"{entry[0]:3.0f}") for fRank 
                    // rounds or formats decimals. We'll use :3.1 to see the fractions.
                    println!("  {:3.1}, [{}, '{}']", rank, entry.0, entry.1);
                }
            }
            _ => {}
        }
    }
}

// Fixed scRank: items with the same value get the same rank (1, 2, 2, 4)
fn sc_rank(data: &[Entry], start: i32) -> Vec<(i32, Entry)> {
    let mut last_result = None;
    let mut last_rank = start;
    let mut results = Vec::new();
    for (i, item) in data.iter().enumerate() {
        if Some(item.0) != last_result {
            last_rank = (i as i32) + start;
        }
        results.push((last_rank, item.clone()));
        last_result = Some(item.0);
    }
    results
}

fn mc_rank(data: &[Entry], start: i32) -> Vec<(i32, Entry)> {
    let mut res = Vec::new();
    let mut i = 0;
    while i < data.len() {
        let val = data[i].0;
        let mut group = Vec::new();
        while i < data.len() && data[i].0 == val {
            group.push(data[i].clone());
            i += 1;
        }
        let rank = (i as i32) + start - 1;
        for item in group {
            res.push((rank, item));
        }
    }
    res
}

fn d_rank(data: &[Entry], start: i32) -> Vec<(i32, Entry)> {
    let mut last_result = None;
    let mut last_rank = start - 1;
    data.iter().map(|item| {
        if Some(item.0) != last_result {
            last_result = Some(item.0);
            last_rank += 1;
        }
        (last_rank, item.clone())
    }).collect()
}

fn o_rank(data: &[Entry], start: i32) -> Vec<(i32, Entry)> {
    data.iter().enumerate()
        .map(|(i, item)| ((i as i32) + start, item.clone()))
        .collect()
}

// Fixed fRank: Uses f32 for fractional division to avoid integer truncation
fn f_rank(data: &[Entry], start: f32) -> Vec<(f32, Entry)> {
    let mut res = Vec::new();
    let mut i = 0;
    while i < data.len() {
        let val = data[i].0;
        let start_idx = i;
        let mut group = Vec::new();
        while i < data.len() && data[i].0 == val {
            group.push(data[i].clone());
            i += 1;
        }
        // Calculate average of the ordinal ranks: (2 + 3) / 2 = 2.5
        let sum_ranks: f32 = (start_idx..i)
            .map(|r| (r as f32) + start)
            .sum();
        let avg_rank = sum_ranks / (group.len() as f32);
        for item in group {
            res.push((avg_rank, item));
        }
    }
    res
}