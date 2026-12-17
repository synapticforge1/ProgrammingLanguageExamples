// Rosetta Code: Terminal control/Clear the screen - https://rosettacode.org/wiki/Terminal_control/Clear_the_screen
// Adapted from the Rosetta Code Rust solution (GFDL 1.3) (D65: adds cursor-home). See ATTRIBUTION.md.
fn main() {
    print!("\x1B[2J\x1B[H");
}
