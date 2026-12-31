---
[dependencies]
---
// Rosetta Code: Subleq - https://rosettacode.org/wiki/Subleq
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the program is read from rsc/subleqCode.txt (shared by all languages) instead of being embedded; the output is the same.
use std::io::{self, Read, Write};

fn subleq(mut a: Vec<i32>) {
    let mut i: i32 = 0;

    while i >= 0 && (i as usize) < a.len() {
        let idx = i as usize;
        let addr_a = a[idx];
        let addr_b = a[idx + 1];
        let addr_c = a[idx + 2];

        if addr_a == -1 {
            // Input
            let mut buffer = [0; 1];
            if io::stdin().read_exact(&mut buffer).is_ok() {
                a[addr_b as usize] = buffer[0] as i32;
            }
        } else if addr_b == -1 {
            // Output
            print!("{}", a[addr_a as usize] as u8 as char);
            io::stdout().flush().unwrap();
        } else {
            // Logic: a[b] = a[b] - a[a]
            let val_a = a[addr_a as usize];
            let b_idx = addr_b as usize;
            a[b_idx] -= val_a;

            if a[b_idx] <= 0 {
                i = addr_c;
                continue;
            }
        }
        i += 3;
    }
}

fn main() {
    // rsc/subleqCode.txt: the number of words, then the words (the task's "Hello, world!" machine code)
    let text = std::fs::read_to_string("rsc/subleqCode.txt").unwrap();
    let program: Vec<i32> = text.split_whitespace().skip(1).map(|s| s.parse().unwrap()).collect();
    subleq(program);
}
