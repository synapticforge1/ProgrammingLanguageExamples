// Rosetta Code: One-time pad - https://rosettacode.org/wiki/One-time_pad
// Transliterated from main_py.py (Rosetta Code has no Rust solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
use std::fs;

const PAD: &str = "rsc/pad.1tp"; // the task's Wikipedia example pad (never changed)
const COPY: &str = "otp_demo.1tp"; // temporary working copy, deleted at the end
const MESSAGE: &str = "SEND MORE MONEY TO THE OLD MILL AT NOON";

// Keep only the letters A-Z (whitespace and the '-' used mark are ignored).
fn letters(s: &str) -> String {
    s.to_uppercase().chars().filter(|c| c.is_ascii_uppercase()).collect()
}

// Vigenere-style letter addition: sign +1 encrypts, -1 decrypts.
fn shift(text: &str, key: &str, sign: i32) -> String {
    text.bytes()
        .zip(key.bytes())
        .map(|(c, k)| ((c as i32 - 65 + sign * (k as i32 - 65) + 26) % 26 + 65) as u8 as char)
        .collect()
}

fn read_lines(path: &str) -> Vec<String> {
    fs::read_to_string(path).unwrap().lines().map(|l| l.to_string()).collect()
}

fn write_lines(path: &str, lines: &[String]) {
    fs::write(path, lines.join("\n") + "\n").unwrap();
}

// Use the next unused pad line: return its index and mark it used with '-'.
fn use_key(lines: &mut [String]) -> usize {
    for i in 0..lines.len() {
        if lines[i].starts_with(' ') {
            lines[i] = format!("-{}", &lines[i][1..]);
            return i;
        }
    }
    panic!("pad is all used up");
}

fn main() {
    fs::copy(PAD, COPY).unwrap();
    let mut lines = read_lines(COPY);
    let used = lines.iter().filter(|l| l.starts_with('-')).count();
    println!("Pad copy {}: {} lines, {} used", COPY, lines.len(), used);

    let plain = letters(MESSAGE);
    println!("Message    : {}", MESSAGE);
    println!("Plaintext  : {}", plain);

    let idx = use_key(&mut lines);
    let key = letters(&lines[idx])[..plain.len()].to_string();
    println!("Pad line   : {}", idx + 1);
    println!("Key letters: {}", key);
    let cipher = shift(&plain, &key, 1);
    println!("Ciphertext : {}", cipher);
    write_lines(COPY, &lines);

    println!("Pad copy after encryption:");
    for line in read_lines(COPY) {
        println!("{}", line.trim_end());
    }

    // The receiver's side: the same pad line, now marked used, decrypts the message.
    let lines = read_lines(COPY);
    let key = letters(&lines[idx])[..cipher.len()].to_string();
    println!("Decrypted  : {}", shift(&cipher, &key, -1));

    fs::remove_file(COPY).unwrap();
    println!("Pad copy deleted.");
}
