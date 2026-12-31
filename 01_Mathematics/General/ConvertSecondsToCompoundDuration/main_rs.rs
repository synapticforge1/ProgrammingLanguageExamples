---
[dependencies]
---
// Rosetta Code: Convert seconds to compound duration - https://rosettacode.org/wiki/Convert_seconds_to_compound_duration
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn duration(mut seconds: u64) -> String {
    if seconds == 0 {
        return "0 sec".to_string();
    }

    let mut t = Vec::new();
    let dm = [60, 60, 24, 7];

    for &divisor in &dm {
        let m = seconds % divisor;
        seconds /= divisor;
        t.push(m);
    }
    t.push(seconds);

    let units = ["wk", "d", "hr", "min", "sec"];
    
    let parts: Vec<String> = t.into_iter()
        .rev()
        .enumerate()
        // Changed 'i' to '_i' to silence the unused variable warning
        .filter(|&(_i, num)| num > 0)
        .map(|(i, num)| format!("{} {}", num, units[i]))
        .collect();

    parts.join(", ")
}

fn main() {
    let test_seconds = [7259, 86400, 6000000];
    
    for &seconds in &test_seconds {
        println!("{:>7} sec = {}", seconds, duration(seconds));
    }
}
