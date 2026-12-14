---
[dependencies]
regex = "1.10"
---
// Rosetta Code: Transliterate English text using the Greek alphabet - https://rosettacode.org/wiki/Transliterate_English_text_using_the_Greek_alphabet
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
use regex::{Captures, Regex};
use std::collections::HashMap;

fn main() {
    // 1. Initialize the replacement map
    // We use a HashMap for quick lookups during the regex match
    let mut replacements = HashMap::new();
    let pairs = [
        ("ch", "χ"),
        ("th", "θ"),
        ("ps", "ψ"),
        ("ph", "φ"),
        ("Ch", "Χ"),
        ("Th", "Θ"),
        ("Ps", "Ψ"),
        ("Ph", "Φ"),
        ("ee", "η"),
        ("ck", "κ"),
        ("rh", "ρ"),
        ("kh", "χ"),
        ("Kh", "Χ"),
        ("oo", "ω"),
        ("a", "α"),
        ("b", "β"),
        ("c", "κ"),
        ("d", "δ"),
        ("e", "ε"),
        ("f", "φ"),
        ("g", "γ"),
        ("h", "η"),
        ("i", "ι"),
        ("j", "ι"),
        ("k", "κ"),
        ("l", "λ"),
        ("m", "μ"),
        ("n", "ν"),
        ("o", "ο"),
        ("p", "π"),
        ("q", "κ"),
        ("r", "ρ"),
        ("s", "σ"),
        ("t", "τ"),
        ("u", "υ"),
        ("v", "β"),
        ("w", "ω"),
        ("x", "ξ"),
        ("y", "υ"),
        ("z", "ζ"),
        ("D", "Δ"),
        ("F", "Φ"),
        ("G", "Γ"),
        ("J", "Ι"),
        ("L", "Λ"),
        ("P", "Π"),
        ("Q", "Κ"),
        ("R", "Ρ"),
        ("S", "Σ"),
        ("Y", "Υ"),
        ("W", "Ω"),
        ("X", "Ξ"),
        ("A", "Α"),
        ("B", "Β"),
        ("C", "Κ"),
        ("E", "Ε"),
        ("H", "Η"),
        ("I", "Ι"),
        ("K", "Κ"),
        ("M", "Μ"),
        ("N", "Ν"),
        ("O", "Ο"),
        ("T", "Τ"),
        ("U", "Υ"),
        ("V", "Β"),
        ("Z", "Ζ"),
    ];

    for (k, v) in pairs {
        replacements.insert(k, v);
    }

    // 2. Build the regex pattern
    // We sort keys by length (descending) so "ch" matches before "c"
    let mut keys: Vec<&&str> = replacements.keys().collect();
    keys.sort_by(|a, b| b.len().cmp(&a.len()));
    let pattern = keys
        .iter()
        .map(|k| regex::escape(k))
        .collect::<Vec<_>>()
        .join("|");
    let re = Regex::new(&pattern).unwrap();

    let english = "I was looking at some rhododendrons in my back garden,\n\
                   dressed in my khaki shorts, when the telephone rang.\n\
                   As I answered it, I cheerfully glimpsed that the July sun\n\
                   caused a fragment of black pine wax to ooze on the velvet quilt\n\
                   laying in my patio.";

    // 3. Perform the primary transliteration
    let translated = re.replace_all(english, |caps: &Captures| {
        replacements.get(&caps[0]).unwrap_or(&&caps[0]).to_string()
    });

    // 4. Handle the "Final Sigma" (ς)
    // \b in Rust regex handles Unicode boundaries well
    let sigma_re = Regex::new(r"σ\b").unwrap();
    let final_result = sigma_re.replace_all(&translated, "ς");

    println!("{}", final_result);
}
