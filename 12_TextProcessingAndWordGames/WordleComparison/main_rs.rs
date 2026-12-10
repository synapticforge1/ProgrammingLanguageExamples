---
[dependencies]
---
// Rosetta Code: Wordle comparison - https://rosettacode.org/wiki/Wordle_comparison
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
use std::collections::HashMap;

fn main() {
    println!("Target -> Guess -> Scores\n");
    let tests = vec![
        ("ALLOW", "LOLLY"),
        ("CHANT", "LATTE"),
        ("ROBIN", "ALERT"),
        ("ROBIN", "SONIC"),
        ("ROBIN", "ROBIN"),
        ("BULLY", "LOLLY"),
        ("ADAPT", "SÅLÅD"),
        ("Ukraine", "Ukraíne"),
        ("BBAAB", "BBBBBAA"),
        ("BBAABBB", "AABBBAA"),
    ];

    for (t, g) in tests {
        println!("{}", wordle_report(t, g));
    }
}

fn wordle_score(target: &str, guess: &str) -> Vec<u8> {
    let t_chars: Vec<char> = target.chars().collect();
    let g_chars: Vec<char> = guess.chars().collect();

    // First pass: Green
    let mut residue = String::new();
    let mut intermediate: Vec<(char, u8)> = Vec::new();

    for (t, g) in t_chars.iter().zip(g_chars.iter()) {
        let (res, score) = green(&residue, *t, *g);
        residue = res;
        intermediate.push(score);
    }

    // Second pass: Amber
    let mut tally = char_counts(&residue);
    let mut final_scores = Vec::new();

    for cn in intermediate {
        let (next_tally, score) = amber(tally, cn);
        tally = next_tally;
        final_scores.push(score);
    }

    final_scores
}

fn green(residue: &str, t: char, g: char) -> (String, (char, u8)) {
    if t == g {
        (residue.to_string(), (g, 2))
    } else {
        (format!("{}{}", residue, t), (g, 0))
    }
}

fn amber(mut tally: HashMap<char, i32>, cn: (char, u8)) -> (HashMap<char, i32>, u8) {
    let (c, n) = cn;
    if n == 2 {
        return (tally, 2);
    }
    let count = *tally.get(&c).unwrap_or(&0);
    if count > 0 {
        tally.insert(c, count - 1);
        (tally, 1)
    } else {
        (tally, 0)
    }
}

fn char_counts(s: &str) -> HashMap<char, i32> {
    let mut counts = HashMap::new();
    for c in s.chars() {
        *counts.entry(c).or_insert(0) += 1;
    }
    counts
}

fn wordle_report(target: &str, guess: &str) -> String {
    if target.chars().count() != 5 {
        return format!("{}: Expected 5 character target.", target);
    }
    if guess.chars().count() != 5 {
        return format!("{}: Expected 5 character guess.", guess);
    }

    let scores = wordle_score(target, guess);
    let names: Vec<&str> = scores
        .iter()
        .map(|&s| match s {
            2 => "green",
            1 => "amber",
            _ => "gray",
        })
        .collect();

    format!(
        "{} -> {} -> {:?} -> {}",
        target,
        guess,
        scores,
        names.join(" ")
    )
}
