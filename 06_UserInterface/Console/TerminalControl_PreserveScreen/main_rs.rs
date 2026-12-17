// Rosetta Code: Terminal control/Preserve screen - https://rosettacode.org/wiki/Terminal_control/Preserve_screen
// Adapted from the Rosetta Code Rust solution (GFDL 1.3) (D65: no sleep, countdown lines match the shared output). See ATTRIBUTION.md.
use std::io::{stdout, Write};

fn main() {
    let mut output = stdout();

    print!("\x1b[?1049h\x1b[H\n");
    println!("Alternate buffer!");

    for i in (1..=5).rev() {
        println!("Going back in: {}", i);
    }

    print!("\x1b[?1049l\n");
    output.flush().unwrap();
}
