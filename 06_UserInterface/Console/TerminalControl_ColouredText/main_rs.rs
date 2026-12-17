// Rosetta Code: Terminal control/Coloured text - https://rosettacode.org/wiki/Terminal_control/Coloured_text
// Based on the Rosetta Code Rust solution (GFDL 1.3) (its ESC and RESET constants), adapted to the shared output. See ATTRIBUTION.md.
// D65: raw ANSI codes. NO_COLOR (which verify sets) is ignored on purpose: the task is to write colour codes.
const ESC: &str = "\x1B[";
const RESET: &str = "\x1B[0m";

fn line(codes: &str, text: &str) {
    print!("{}{}{}\n", codes, text, RESET);
}

fn main() {
    line(&format!("{}31m", ESC), "FATAL ERROR! Cannot write to /boot/vmlinuz-3.2.0-33-generic");
    line(&format!("{0}44m{0}33m", ESC), "What a cute console!");
    line("", &format!("This is an {0}1mimportant{0}22m word", ESC));
    line(&format!("{}33m", ESC), "Rosetta Code!");
    line(&format!("{}36m", ESC), "Rosetta Code!");
    line(&format!("{}32m", ESC), "Rosetta Code!");
    line(&format!("{}35m", ESC), "Rosetta Code!");
    line(&format!("{0}43m{0}34m{0}1m", ESC), &format!("{} == Good Bye!", " ".repeat(40)));
}
