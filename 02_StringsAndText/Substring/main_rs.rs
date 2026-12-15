---
[dependencies]
---
// Rosetta Code: Substring - https://rosettacode.org/wiki/Substring
// Based on the Rosetta Code Rust solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The RC "all but last" line used .rev(), which prints the string reversed; here it takes all but the last character.
fn main() {
    let s = "abcdefgh";
    let n = 2;
    let m = 3;

    // Print 3 characters starting at the 2nd character (bcd)
    println!("{}", s.chars().skip(n - 1).take(m).collect::<String>());

    // Print all characters starting at the 2nd character (bcdefgh)
    println!("{}", s.chars().skip(n - 1).collect::<String>());

    // Print all characters except the last (abcdefg)
    println!("{}", s.chars().take(s.chars().count() - 1).collect::<String>());

    // Print 3 characters starting with 'd' (def)
    let cpos = s.find('d').unwrap();
    println!("{}", s[cpos..].chars().take(m).collect::<String>());

    // Print 3 characters starting with "cd" (cde)
    let spos = s.find("cd").unwrap();
    println!("{}", s[spos..].chars().take(m).collect::<String>());
}
