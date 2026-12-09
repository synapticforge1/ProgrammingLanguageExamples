use std::collections::HashMap;
//use std::fs::File;
//use std::io::Read;
use std::io::Result;
//use std::io::Write;
//use std::path::Path;
use std::vec::Vec;

fn main() -> Result<()> {
    let url = "http://wiki.puzzlers.org/pub/wordlists/unixdict.txt";
    let words = read_text_from_url(url)?;
    let words: Vec<&str> = words.split("\n").collect();
    let mut anagram: HashMap<Vec<char>, Vec<String>> = HashMap::new();
    for word in words {
        let sorted_word: Vec<char> = word.chars().collect();
        let mut sorted_word = sorted_word;
        sorted_word.sort();
        anagram.entry(sorted_word).or_insert(Vec::new()).push(word.to_string());
    }
    let count = anagram.values().map(|v| v.len()).max().unwrap_or(0);
    for ana in anagram.values() {
        if ana.len() >= count {
            println!("{:?}", ana);
        }
    }
    Ok(())
}

fn read_text_from_url(url: &str) -> Result<String> {
    let mut response = reqwest::blocking::get(url)?;
    let mut content = String::new();
    response.read_to_string(&mut content)?;
    Ok(content)
}