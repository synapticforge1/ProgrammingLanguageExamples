// Rosetta Code: Transliterate English text using the Greek alphabet - https://rosettacode.org/wiki/Transliterate_English_text_using_the_Greek_alphabet
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

// Two-letter keys come first so "ch" is found before "c" (same order as main_py.py).
let rep: [(String, String)] = [
    ("ch", "χ"), ("th", "θ"), ("ps", "ψ"), ("ph", "φ"), ("Ch", "Χ"), ("Th", "Θ"), ("Ps", "Ψ"), ("Ph", "Φ"),
    ("ee", "η"), ("ck", "κ"), ("rh", "ρ"), ("kh", "χ"), ("Kh", "Χ"), ("oo", "ω"),
    ("a", "α"), ("b", "β"), ("c", "κ"), ("d", "δ"), ("e", "ε"), ("f", "φ"), ("g", "γ"), ("h", "η"), ("i", "ι"),
    ("j", "ι"), ("k", "κ"), ("l", "λ"), ("m", "μ"), ("n", "ν"), ("o", "ο"), ("p", "π"), ("q", "κ"), ("r", "ρ"),
    ("s", "σ"), ("t", "τ"), ("u", "υ"), ("v", "β"), ("w", "ω"), ("x", "ξ"), ("y", "υ"), ("z", "ζ"),
    ("D", "Δ"), ("F", "Φ"), ("G", "Γ"), ("J", "Ι"), ("L", "Λ"), ("P", "Π"), ("Q", "Κ"), ("R", "Ρ"), ("S", "Σ"),
    ("Y", "Υ"), ("W", "Ω"), ("X", "Ξ"), ("A", "Α"), ("B", "Β"), ("C", "Κ"), ("E", "Ε"), ("H", "Η"), ("I", "Ι"),
    ("K", "Κ"), ("M", "Μ"), ("N", "Ν"), ("O", "Ο"), ("T", "Τ"), ("U", "Υ"), ("V", "Β"), ("Z", "Ζ"),
]

let english = Array("I was looking at some rhododendrons in my back garden,\n"
    + "dressed in my khaki shorts, when the telephone rang.\n"
    + "As I answered it, I cheerfully glimpsed that the July sun\n"
    + "caused a fragment of black pine wax to ooze on the velvet quilt\n"
    + "laying in my patio.")

var out = ""
var pos = 0
outer: while pos < english.count {
    for (key, val) in rep {
        let k = Array(key)
        if pos + k.count <= english.count && Array(english[pos..<pos + k.count]) == k {
            // a final s (not followed by a letter) becomes the final sigma
            let nextIsLetter = pos + 1 < english.count && english[pos + 1].isLetter
            out += (key == "s" && !nextIsLetter) ? "ς" : val
            pos += k.count
            continue outer
        }
    }
    out.append(english[pos])
    pos += 1
}
print(out)
