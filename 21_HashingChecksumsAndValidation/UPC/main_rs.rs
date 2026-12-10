---
[dependencies]
---
// Rosetta Code: UPC - https://rosettacode.org/wiki/UPC
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
use std::collections::HashMap;

fn main() {
    let mut left_digits = HashMap::new();
    left_digits.insert("   ## #", 0); left_digits.insert("  ##  #", 1);
    left_digits.insert("  #  ##", 2); left_digits.insert(" #### #", 3);
    left_digits.insert(" #   ##", 4); left_digits.insert(" ##   #", 5);
    left_digits.insert(" # ####", 6); left_digits.insert(" ### ##", 7);
    left_digits.insert(" ## ###", 8); left_digits.insert("   # ##", 9);

    let mut right_digits = HashMap::new();
    for (k, v) in &left_digits {
        let flipped: String = k.chars().map(|c| if c == ' ' { '#' } else { ' ' }).collect();
        right_digits.insert(flipped, *v);
    }

    let barcodes = vec![
        "         # #   # ##  #  ## #   ## ### ## ### ## #### # # # ## ##  #   #  ##  ## ###  # ##  ## ### #  # #       ",
        "        # # #   ##   ## # #### #   # ## #   ## #   ## # # # ###  # ###  ##  ## ###  # #  ### ###  # # #         ",
        "         # #    # # #  ###  #   #    # #  #   #    # # # # ## #   ## #   ## #   ##   # # #### ### ## # #         ",
        "       # # ##  ## ##  ##   #  #   #  # ###  # ##  ## # # #   ## ##  #  ### ## ## #   # #### ## #   # #        ",
        "         # # ### ## #   ## ## ###  ##  # ##   #   # ## # # ### #  ## ##  #    # ### #  ## ##  #      # #          ",
        "          # #  #   # ##  ##  #   #   #  # ##  ##  #   # # # # #### #  ##  # #### #### # #  ##  # #### # #         ",
        "         # #  #  ##  ##  # #   ## ##   # ### ## ##   # # # #  #   #   #  #  ### # #    ###  # #  #   # #        ",
        "        # # #    # ##  ##   #  # ##  ##  ### #   #  # # # ### ## ## ### ## ### ### ## #  ##  ### ## # #         ",
        "         # # ### ##   ## # # #### #   ## # #### # #### # # #   #  # ###  #    # ###  # #    # ###  # # #       ",
        "        # # # #### ##   # #### # #   ## ## ### #### # # # #  ### # ###  ###  # # ###  #    # #  ### # #         ",
    ];

    for b in barcodes {
        let candidate = b.trim();
        let (valid, res) = decode(candidate, &left_digits, &right_digits);
        
        if valid {
            println!("{:?}", res);
        } else {
            let reversed: String = candidate.chars().rev().collect();
            let (valid_rev, res_rev) = decode(&reversed, &left_digits, &right_digits);
            if valid_rev {
                println!("{:?} Upside down", res_rev);
            } else {
                let final_res = if res.len() >= res_rev.len() { res } else { res_rev };
                if final_res.len() == 12 { 
                    println!("Invalid checksum"); 
                } else { 
                    println!("Invalid digit(s)"); 
                }
            }
        }
    }
}

fn decode(candidate: &str, left: &HashMap<&str, i32>, right: &HashMap<String, i32>) -> (bool, Vec<i32>) {
    let mut pos = 0;
    let mut output = Vec::new();

    if !candidate[pos..].starts_with("# #") { return (false, output); }
    pos += 3;

    for _ in 0..6 {
        if candidate.len() < pos + 7 { return (false, output); }
        if let Some(&v) = left.get(&candidate[pos..pos+7]) {
            output.push(v); pos += 7;
        } else { return (false, output); }
    }

    if !candidate[pos..].starts_with(" # # ") { return (false, output); }
    pos += 5;

    for _ in 0..6 {
        if candidate.len() < pos + 7 { return (false, output); }
        let part = &candidate[pos..pos+7];
        if let Some(&v) = right.get(part) {
            output.push(v); pos += 7;
        } else { return (false, output); }
    }

    if !candidate[pos..].starts_with("# #") { return (false, output); }

    // Checksum logic
    let sum: i32 = output.iter().enumerate()
        .map(|(i, &v)| if i % 2 == 0 { v * 3 } else { v })
        .sum();
    (sum % 10 == 0, output)
}