// Rosetta Code: Strip control codes and extended characters from a string - https://rosettacode.org/wiki/Strip_control_codes_and_extended_characters_from_a_string
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
func strippedCtl(_ s: String) -> String {
    var out = String.UnicodeScalarView()
    for u in s.unicodeScalars where 31 < u.value && u.value != 127 {
        out.append(u)
    }
    return String(out)
}

func stripped(_ s: String) -> String {
    var out = String.UnicodeScalarView()
    for u in s.unicodeScalars where 31 < u.value && u.value < 127 {
        out.append(u)
    }
    return String(out)
}

let s = "\u{8}a\u{0}b\n\rc\u{c}d\u{c3}"
print(strippedCtl(s))
print(stripped(s))
