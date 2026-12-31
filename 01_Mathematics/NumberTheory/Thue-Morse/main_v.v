// Rosetta Code: Thue-Morse - https://rosettacode.org/wiki/Thue-Morse
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed from the RC program: thue_morse no longer prints a blank line; main prints each step on its own line.
fn thue_morse(previous string) string {
    mut tm := ""
    for ch in previous {
        if ch == `1` { tm += "0" } else { tm += "1" }
    }
    return previous + tm
}

fn main() {
    mut tm := "0"
    println(tm)
    for _ in 1 .. 7 {
        tm = thue_morse(tm)
        println(tm)
    }
}
