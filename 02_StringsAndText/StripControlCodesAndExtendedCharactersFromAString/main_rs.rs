// Rosetta Code: Strip control codes and extended characters from a string - https://rosettacode.org/wiki/Strip_control_codes_and_extended_characters_from_a_string
// Based on the Rosetta Code Rust solution (GFDL 1.3), with the shared test data. Replaces the earlier placeholder (D17). See ATTRIBUTION.md.
// Changed (D50): prints both task results, controls stripped and then controls and extended characters stripped (was: only the combined result).
fn stripped_ctl(tostrip: &str) -> String {
    return tostrip.chars().filter(|c| !c.is_ascii_control()).collect();
}

fn stripped(tostrip: &str) -> String {
    return tostrip
        .chars()
        .filter(|c| !c.is_ascii_control() && c.is_ascii())
        .collect();
}

fn main() {
    println!("{}", stripped_ctl("\x08a\x00b\n\rc\x0cd\u{00c3}"));
    println!("{}", stripped("\x08a\x00b\n\rc\x0cd\u{00c3}"));
}
