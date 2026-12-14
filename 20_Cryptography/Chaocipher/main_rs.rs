---
[dependencies]
---

// Rosetta Code: Chaocipher - https://rosettacode.org/wiki/Chaocipher
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D5): permu no longer reverses the prefix (RC moves the prefix to the end unchanged); added the decryption round trip (D line).

fn main() {
    let lalpha = "HXUCZVAMDSLKPEFJRIGTWOBNYQ";
    let ralpha = "PTLNBQDEOYSFAVZKGJRIHWXUMC";
    let msg = "WELLDONEISBETTERTHANWELLSAID";

    println!("L: {}", lalpha);
    println!("R: {}", ralpha);
    println!("I: {}", msg);

    let output = do_chao(msg, lalpha, ralpha, 1, 0);
    println!("O: {}\n", output);

    // Step-by-step state logging
    do_chao(msg, lalpha, ralpha, 1, 1);

    println!();
    println!("D: {}", do_chao(&output, lalpha, ralpha, 0, 0));
}

fn do_chao(msg: &str, lalpha: &str, ralpha: &str, en: i32, show: i32) -> String {
    let msg_cleaned = correct_case(msg);
    let mut out = String::new();
    let mut l_alpha_var = lalpha.to_string();
    let mut r_alpha_var = ralpha.to_string();

    if show == 1 {
        println!("{}", "=".repeat(54));
        println!("          left:{: >21}right: ", "");
        println!("{}", "=".repeat(54));
        println!("{} {}\n", l_alpha_var, r_alpha_var);
    }

    for l in msg_cleaned.chars() {
        if en == 1 {
            let (new_l, new_r) = rotate_wheels(&l_alpha_var, &r_alpha_var, l);
            l_alpha_var = new_l;
            r_alpha_var = new_r;
            out.push(l_alpha_var.chars().next().unwrap());
        } else {
            let (new_r, new_l) = rotate_wheels(&r_alpha_var, &l_alpha_var, l);
            r_alpha_var = new_r;
            l_alpha_var = new_l;
            out.push(r_alpha_var.chars().next().unwrap());
        }

        let (scrambled_l, scrambled_r) = scramble_wheels(&l_alpha_var, &r_alpha_var);
        l_alpha_var = scrambled_l;
        r_alpha_var = scrambled_r;

        if show == 1 {
            println!("{} {}", l_alpha_var, r_alpha_var);
        }
    }
    out
}

fn correct_case(str: &str) -> String {
    str.chars()
        .filter(|c| c.is_ascii_alphabetic())
        .map(|c| c.to_ascii_uppercase())
        .collect()
}

fn rotate_wheels(lalph: &str, ralph: &str, key: char) -> (String, String) {
    let newin = ralph.find(key).unwrap_or(0);
    (permu(lalph, newin), permu(ralph, newin))
}

fn permu(alp: &str, num: usize) -> String {
    let prefix: String = alp.chars().take(num).collect();
    let suffix: String = alp.chars().skip(num).collect();
    format!("{}{}", suffix, prefix)
}

fn scramble_wheels(lalph: &str, ralph: &str) -> (String, String) {
    let l_chars: Vec<char> = lalph.chars().collect();
    let r_chars: Vec<char> = ralph.chars().collect();

    // Left alphabet permutation logic
    let mut scrambled_l = String::new();
    scrambled_l.push(l_chars[0]);
    scrambled_l.push_str(&l_chars[2..14].iter().collect::<String>());
    scrambled_l.push(l_chars[1]);
    scrambled_l.push_str(&l_chars[14..].iter().collect::<String>());

    // Right alphabet permutation logic
    let mut scrambled_r = String::new();
    scrambled_r.push_str(&r_chars[1..3].iter().collect::<String>());
    scrambled_r.push_str(&r_chars[4..15].iter().collect::<String>());
    scrambled_r.push(r_chars[3]);
    scrambled_r.push_str(&r_chars[15..].iter().collect::<String>());
    scrambled_r.push(r_chars[0]);

    (scrambled_l, scrambled_r)
}