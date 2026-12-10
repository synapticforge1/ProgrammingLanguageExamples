// Rosetta Code: Wordiff - https://rosettacode.org/wiki/Wordiff
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
use std::collections::HashSet;
use std::fs::File;
use std::io::{self, BufRead};
use std::path::Path;

// Interactive game, run with a fixed script so the output is the same every time: the players'
// line and the moves come from SCRIPTED_INPUT instead of the keyboard, and the start word is fixed.
const START_WORD: &str = "boat";
const SCRIPTED_INPUT: [&str; 8] = ["alice bob", "coat", "cat", "cart", "dart", "dirt", "dirty", "dusty"];

/// Stand-in for reading a line: print the prompt and the next scripted line, as a terminal would show them.
fn read_line(prompt: &str, script: &mut std::slice::Iter<&str>) -> String {
    let line = script.next().expect("script ran out");
    println!("{}{}", prompt, line);
    line.to_string()
}

fn load_dictionary(path: &Path) -> HashSet<String> {
    let file = File::open(path).expect("Could not open words.txt. Ensure it is in rsc/");
    let reader = io::BufReader::new(file);

    reader.lines()
        .filter_map(|l| l.ok())
        .map(|l| l.trim().to_lowercase())
        .filter(|l| l.len() >= 3 && l.chars().all(|c| c.is_ascii_lowercase()))
        .collect()
}

fn get_players(script: &mut std::slice::Iter<&str>) -> Vec<String> {
    let prompt = "Space separated list of contestants (leave empty for single player): ";
    let names = read_line(prompt, script);
    let names = names.trim();
    if names.is_empty() {
        return vec!["User".to_string()];
    }
    names.split_whitespace().map(|n| {
        let mut c = n.chars();
        match c.next() {
            Some(f) => f.to_uppercase().collect::<String>() + &c.as_str().to_lowercase(),
            None => String::new(),
        }
    }).collect()
}

fn is_wordiff(history: &[String], word: &str, dic: &HashSet<String>, comment: bool) -> bool {
    if !dic.contains(word) {
        if comment { println!("That word is not in my dictionary"); }
        return false;
    }
    if history.iter().any(|h| h == word) {
        if comment { println!("That word was already used."); }
        return false;
    }

    let prev = history[history.len() - 1].as_str();
    let w_chars: Vec<char> = word.chars().collect();
    let p_chars: Vec<char> = prev.chars().collect();

    if w_chars.len() < p_chars.len() {
        // Removal of one letter
        let ans = (0..p_chars.len()).any(|i| {
            let mut temp = p_chars.clone();
            temp.remove(i);
            temp == w_chars
        });
        if !ans && comment { println!("Word is not derived by removal of one letter."); }
        ans
    } else if w_chars.len() > p_chars.len() {
        // Insertion of one letter: the letters of word beyond those of prev must be exactly one
        let mut diff = [0i32; 26];
        for &c in &w_chars { diff[(c as u8 - b'a') as usize] += 1; }
        for &c in &p_chars { diff[(c as u8 - b'a') as usize] -= 1; }
        let extra: i32 = diff.iter().filter(|&&d| d > 0).sum();
        if extra != 1 {
            if comment { println!("More than one character insertion difference."); }
            return false;
        }
        let ans = (0..w_chars.len()).any(|i| {
            let mut temp = w_chars.clone();
            temp.remove(i);
            temp == p_chars
        });
        if !ans && comment { println!("Word is not derived by insertion of one letter."); }
        ans
    } else {
        // Change of exactly one letter
        let diffcount = w_chars.iter().zip(p_chars.iter()).filter(|(a, b)| a != b).count();
        if diffcount != 1 {
            if comment { println!("More or less than exactly one character changed."); }
            return false;
        }
        true
    }
}

/// Valid alternative words, in alphabetical order, at most `limit` of them.
fn could_have_got(history: &[String], dic: &HashSet<String>, limit: usize) -> Vec<String> {
    let mut found: Vec<String> = dic.iter()
        .filter(|w| !history.contains(w) && is_wordiff(history, w, dic, false))
        .cloned()
        .collect();
    found.sort();
    found.truncate(limit);
    found
}

fn main() {
    println!("--- WELCOME TO WORDIFF ---");
    println!("HOW TO PLAY: Enter a word that changes, adds, or removes exactly ONE letter.");
    println!("Example: CAT -> COAT -> BOAT -> BOT");
    println!("{}", "-".repeat(26));

    println!("Initializing dictionary...");
    let dict_path = Path::new("rsc").join("words.txt");
    let dic = load_dictionary(&dict_path);

    if dic.is_empty() {
        println!("Dictionary could not be loaded. Please ensure 'rsc/words.txt' exists.");
        return;
    }

    // The start word must be three or four letters long
    let start = START_WORD.to_string();
    assert!(dic.contains(&start) && (start.len() == 3 || start.len() == 4));
    let mut history = vec![start.clone()];

    let mut script = SCRIPTED_INPUT.iter();
    let players = get_players(&mut script);
    println!("\nStarting word: {}", start);

    let mut turn = 0;
    loop {
        let name = &players[turn % players.len()];
        turn += 1;
        let current = history[history.len() - 1].clone();
        let word = read_line(&format!("{} ({}): ", name, current), &mut script).trim().to_lowercase();

        if is_wordiff(&history, &word, &dic, true) {
            history.push(word);
        } else {
            println!("\nGAME OVER {}!", name);
            let suggestions = could_have_got(&history, &dic, 10);
            if !suggestions.is_empty() {
                println!("You could have used: {}", suggestions.join(", "));
            }
            break;
        }
    }
}
