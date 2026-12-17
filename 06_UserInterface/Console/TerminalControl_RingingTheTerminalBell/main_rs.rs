// Rosetta Code: Terminal control/Ringing the terminal bell - https://rosettacode.org/wiki/Terminal_control/Ringing_the_terminal_bell
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fn main() {
    print!("\x07\n");
}
