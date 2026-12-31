// Rosetta Code: Sørensen–Dice coefficient - https://rosettacode.org/wiki/Sorensen%E2%80%93Dice_coefficient
// Transliterated from main_py.py (Rosetta Code has no Rust solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
use std::collections::HashMap;
use std::fs;

// convert a phrase into a count of bigram tokens of its words
fn tokenizetext(txt: &str) -> HashMap<String, usize> {
    let mut tokens: HashMap<String, usize> = HashMap::new();
    for wrd in txt.to_lowercase().split(' ') {
        let chars: Vec<char> = wrd.chars().collect();
        if chars.len() == 1 {
            *tokens.entry(wrd.to_string()).or_insert(0) += 1;
        } else {
            for i in 0..chars.len().saturating_sub(1) {
                let k: String = chars[i..i + 2].iter().collect();
                *tokens.entry(k).or_insert(0) += 1;
            }
        }
    }
    tokens
}

// Sorenson-Dice similarity of multisets
fn sorenson_dice(text1: &str, text2: &str) -> f64 {
    let bc1 = tokenizetext(text1);
    let bc2 = tokenizetext(text2);
    let inter: usize = bc1
        .iter()
        .map(|(k, n)| (*n).min(*bc2.get(k).unwrap_or(&0)))
        .sum();
    let total: usize = bc1.values().sum::<usize>() + bc2.values().sum::<usize>();
    2.0 * inter as f64 / total as f64
}

fn main() {
    let data = fs::read_to_string("rsc/tasklist_sorenson.txt").expect("rsc/tasklist_sorenson.txt");
    let alltasks: Vec<&str> = data.split('\n').collect();
    for testtext in ["Primordial primes", "Sunkist-Giuliani formula", "Sieve of Euripides", "Chowder numbers"] {
        let mut taskvalues: Vec<(f64, &str)> = alltasks.iter().map(|t| (sorenson_dice(testtext, t), *t)).collect();
        // value descending, ties by task text descending
        taskvalues.sort_by(|a, b| b.0.partial_cmp(&a.0).unwrap().then_with(|| b.1.cmp(a.1)));
        println!("\n{}:", testtext);
        for (val, task) in taskvalues.iter().take(5) {
            println!("  {:.6}  {}", val, task);
        }
    }
}
