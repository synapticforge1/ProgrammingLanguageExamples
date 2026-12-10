---
[dependencies]
---
// Rosetta Code: Superpermutation minimisation - https://rosettacode.org/wiki/Superpermutation_minimisation
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
use std::collections::{HashSet, VecDeque};
use std::time::Instant;

fn main() {
    let maxn = 7;
    let mut longest: Vec<usize> = vec![0; maxn + 1];
    for i in 0..=maxn {
        longest[i] = factorial(i) * i;
    }

    println!("Generate a short Superpermutation of n characters A... as a string using various algorithms.");

    let algorithms: Vec<(&str, &str, fn(usize) -> String)> = vec![
        ("s_perm0", "Uses greedy algorithm of adding another char (or two, or three, ...)\nuntil an unseen perm is formed in the last n chars", s_perm_0),
        ("s_perm1", "Uses algorithm of concatenating all perms in order if not already part\nof concatenation.", s_perm_1),
        ("s_perm2", "Uses algorithm of concatenating all perms in order first-last-nextfirst-\nnextlast... if not already part of concatenation.", s_perm_2),
        ("s_perm3_max", "Uses algorithm of concatenating all perms in order first,\nnext_with_MOST_chars_in_same_position_as_last_n_chars, ...", s_perm_3_max),
        ("s_perm3_min", "Uses algorithm of concatenating all perms in order first,\nnext_with_LEAST_chars_in_same_position_as_last_n_chars, ...", s_perm_3_min),
    ];

    let mut weights: Vec<(&str, f64)> = Vec::new();
    let mut runtimes: Vec<(&str, f64)> = Vec::new();

    for (name, doc, func) in algorithms {
        println!("\n###\n### {}\n###", name);
        println!("\n{}\n", doc);
        let mut total_weight = 1.0;
        let mut total_runtime = 0.0;

        for n in 1..=maxn {
            let start = Instant::now();
            let sp = func(n);
            let duration = start.elapsed().as_secs_f64() * 1000.0;
            total_runtime += duration;

            let len_sp = sp.len();
            let wt = (len_sp as f64 / longest[n] as f64).powi(2);
            println!(
                "  For N={}: SP length {:5} Max: {:5} Weight: {:5.2}",
                n, len_sp, longest[n], wt
            );
            total_weight *= wt;
        }

        let overall_weight = 1.0 / total_weight.powf(1.0 / maxn as f64);
        println!("{:>29} Overall Weight: {:5.2}", "", overall_weight);
        // Timings differ on every run: they go to stderr (D18), not into the compared output.
        eprintln!("  {}: {:.1} seconds", name, total_runtime / 1000.0);

        weights.push((name, overall_weight));
        runtimes.push((name, total_runtime));
    }

    println!("\n###\n### Algorithms ordered by shortest superpermutations first\n###");
    weights.sort_by(|a, b| b.1.partial_cmp(&a.1).unwrap());
    for (name, weight) in weights {
        println!("{:>12} ({:.3})", name, weight);
    }

    eprintln!("\n###\n### Algorithms ordered by shortest runtime first\n###");
    runtimes.sort_by(|a, b| a.1.partial_cmp(&b.1).unwrap());
    for (name, time) in runtimes {
        eprintln!("{:>12} ({:.3})", name, time / 1000.0);
    }
}

// --- Algorithm Implementations ---

fn s_perm_0(n: usize) -> String {
    let all_chars: String = "ABCDEFGHIJKLMNOPQRSTUVWXYZ".chars().take(n).collect();
    let all_perms = generate_permutations(&all_chars);
    let mut sp = all_perms[0].clone();
    let mut to_find: HashSet<String> = all_perms.iter().skip(1).cloned().collect();

    while !to_find.is_empty() {
        let mut found = false;
        for skip in 1..n {
            let sub_start = sp.len().saturating_sub(n);
            let context = &sp[sub_start..];
            let trial_adds = generate_permutations(&context[..skip]);

            for trial_add in trial_adds {
                let combined = format!("{}{}", sp, trial_add);
                let trial_perm = &combined[combined.len() - n..];
                if to_find.contains(trial_perm) {
                    sp.push_str(&trial_add);
                    to_find.remove(trial_perm);
                    found = true;
                    break;
                }
            }
            if found {
                break;
            }
        }
        if !found {
            break;
        }
    }

    validate(&sp, &all_perms);
    sp
}

fn s_perm_1(n: usize) -> String {
    let all_chars: String = "ABCDEFGHIJKLMNOPQRSTUVWXYZ".chars().take(n).collect();
    let mut perms = generate_permutations(&all_chars);
    perms.sort();
    let mut sp = String::new();

    while let Some(nxt) = perms.pop() {
        if !sp.contains(&nxt) {
            sp.push_str(&nxt);
        }
    }

    validate(&sp, &generate_permutations(&all_chars));
    sp
}

fn s_perm_2(n: usize) -> String {
    let all_chars: String = "ABCDEFGHIJKLMNOPQRSTUVWXYZ".chars().take(n).collect();
    let mut perms_vec = generate_permutations(&all_chars);
    perms_vec.sort();
    let mut perms = VecDeque::from(perms_vec);
    let mut sp = String::new();

    while let Some(nxt) = perms.pop_front() {
        if !sp.contains(&nxt) {
            sp.push_str(&nxt);
        }
        if let Some(nxt_back) = perms.pop_back() {
            if !sp.contains(&nxt_back) {
                sp.push_str(&nxt_back);
            }
        }
    }

    validate(&sp, &generate_permutations(&all_chars));
    sp
}

fn s_perm_3(n: usize, cmp_factor: i32) -> String {
    let all_chars: String = "ABCDEFGHIJKLMNOPQRSTUVWXYZ".chars().take(n).collect();
    let mut perms = generate_permutations(&all_chars);
    perms.sort();
    let mut sp = String::new();

    while !perms.is_empty() {
        let last_n = if sp.len() < n {
            &sp
        } else {
            &sp[sp.len() - n..]
        };

        let mut best_idx = 0;
        let mut best_val = i32::MIN;

        for (i, current) in perms.iter().enumerate() {
            let score = count_matching_chars(current, last_n) as i32 * cmp_factor;
            if score > best_val {
                best_val = score;
                best_idx = i;
            }
        }

        let nxt = perms.remove(best_idx);
        if !sp.contains(&nxt) {
            sp.push_str(&nxt);
        }
    }

    validate(&sp, &generate_permutations(&all_chars));
    sp
}

fn s_perm_3_max(n: usize) -> String {
    s_perm_3(n, 1)
}
fn s_perm_3_min(n: usize) -> String {
    s_perm_3(n, -1)
}

// --- Helpers ---

fn generate_permutations(s: &str) -> Vec<String> {
    let mut results = Vec::new();

    fn permute_recursive(prefix: String, remaining: String, out: &mut Vec<String>) {
        if remaining.is_empty() {
            out.push(prefix);
        } else {
            for (i, c) in remaining.char_indices() {
                let mut next_rem = remaining.clone();
                next_rem.remove(i);
                let mut next_prefix = prefix.clone();
                next_prefix.push(c);
                permute_recursive(next_prefix, next_rem, out);
            }
        }
    }

    permute_recursive(String::new(), s.to_string(), &mut results);
    results
}

fn count_matching_chars(s1: &str, s2: &str) -> usize {
    s1.chars()
        .zip(s2.chars())
        .filter(|(c1, c2)| c1 == c2)
        .count()
}

fn factorial(n: usize) -> usize {
    (1..=n).product()
}

fn validate(result: &str, all_perms: &[String]) {
    if !all_perms.iter().all(|p| result.contains(p)) {
        panic!("Not all permutations are included in the result");
    }
}
