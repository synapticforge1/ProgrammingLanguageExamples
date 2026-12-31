---
[dependencies]
---
// Rosetta Code: Thue-Morse - https://rosettacode.org/wiki/Thue-Morse
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn main() {
    let mut m = vec![0u8]; // Use 0 and 1 as bytes
    print_sequence(&m);

    for _ in 0..6 {
        // Create the complement of the current sequence
        let complement: Vec<u8> = m.iter().map(|&bit| 1 - bit).collect();

        // Append the complement to the original
        m.extend(complement);
        print_sequence(&m);
    }
}

fn print_sequence(seq: &[u8]) {
    let s: String = seq
        .iter()
        .map(|&b| if b == 0 { '0' } else { '1' })
        .collect();
    println!("{}", s);
}
