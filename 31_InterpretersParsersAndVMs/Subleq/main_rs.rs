---
[dependencies]
---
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
    let program = vec![
        15, 17, -1, 17, -1, -1, 16, 1, -1, 16, 3, -1, 15, 15, 0, 0, -1, 72, 101, 108, 108, 111, 44,
        32, 119, 111, 114, 108, 100, 33, 10, 0,
    ];
    subleq(program);
}
