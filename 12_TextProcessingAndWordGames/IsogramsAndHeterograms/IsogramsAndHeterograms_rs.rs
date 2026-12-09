use std::collections::{HashMap, HashSet};
use std::fs;

fn main() {
    let contents = fs::read_to_string("unixdict.txt").expect("Something went wrong reading the file");
    let words: Vec<&str> = contents.lines().collect();
    let mut isograms: HashMap<Option<usize>, Vec<&str>> = HashMap::new();

    for word in words.iter() {
        let char_counts: HashMap<char, usize> = word.to_lowercase().chars().fold(HashMap::new(), |mut acc, c| {
            *acc.entry(c).or_insert(0) += 1;
            acc
        });
        let values: HashSet<usize> = char_counts.values().cloned().collect();
        if values.len() == 1 {
            let key = char_counts.values().next().cloned();
            isograms.entry(key).or_insert_with(Vec::new).push(word);
        } else {
            isograms.entry(None).or_insert_with(Vec::new).push(word);
        }
    }

    isograms.remove(&None);
    for (_, v) in isograms.iter_mut() {
        v.sort_by(|a, b| b.len().cmp(&a.len()).then_with(|| a.cmp(b)));
    }

    let mut keys: Vec<Option<usize>> = isograms.keys().cloned().collect();
    keys.sort_by(|a, b| b.cmp(a));

    for key in keys.iter().filter_map(|k| *k) {
        if key > 1 {
            if let Some(words) = isograms.get(&Some(key)) {
                println!("({}) {}-isograms: {:?}", words.len(), key, words);
            }
        }
    }

    let min_chars = 10;
    if let Some(large_heterograms) = isograms.get(&Some(1)) {
        let large_heterograms: Vec<&&str> = large_heterograms.iter().filter(|word| word.len() > min_chars).collect();
        println!("\n({}) heterograms with more than {} chars:", large_heterograms.len(), min_chars);
        for word in large_heterograms {
            println!("{}", word);
        }
    }
}