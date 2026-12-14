---
[dependencies]
---
// Rosetta Code: Move-to-front algorithm - https://rosettacode.org/wiki/Move-to-front_algorithm
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
fn m2f_encode(s: &str, st: &mut Vec<char>) -> Vec<usize> {
    s.chars()
        .map(|ch| {
            // Find the index of the character in the symbol table
            let index = st
                .iter()
                .position(|&x| x == ch)
                .expect("Character not in table");

            // Move the character to the front: remove it then insert at index 0
            let item = st.remove(index);
            st.insert(0, item);

            index
        })
        .collect()
}

fn m2f_decode(sq: &[usize], st: &mut Vec<char>) -> String {
    sq.iter()
        .map(|&i| {
            // Retrieve the character at the specified index
            let ch = st[i];

            // Move the character to the front
            let item = st.remove(i);
            st.insert(0, item);

            ch
        })
        .collect()
}

fn main() {
    let alphabet: Vec<char> = "abcdefghijklmnopqrstuvwxyz".chars().collect();
    let test_strings = vec!["broood", "bananaaa", "hiphophiphop"];

    for s in test_strings {
        // We pass a clone of the alphabet to maintain the original state for each test
        let mut encoding_table = alphabet.clone();
        let encoded = m2f_encode(s, &mut encoding_table);

        let mut decoding_table = alphabet.clone();
        let decoded = m2f_decode(&encoded, &mut decoding_table);

        println!(
            "{:>14} encodes to {:?}, decodes back to '{}'",
            format!("'{}'", s), encoded, decoded
        );

        // Ensure the transformation is lossless
        assert_eq!(
            s, decoded,
            "Whoops! Decoded string does not match original."
        );
    }
}
