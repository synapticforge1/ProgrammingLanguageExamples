// Rosetta Code: URL encoding - https://rosettacode.org/wiki/URL_encoding
// Transliterated from main_c.c (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
func encode(_ s: String) -> String {
    let hex = Array("0123456789ABCDEF")
    var out = ""
    for c in s.utf8 {
        let alnum = (c >= 48 && c <= 57) || (c >= 65 && c <= 90) || (c >= 97 && c <= 122)
        if alnum {
            out.append(Character(UnicodeScalar(c)))
        } else {
            out.append("%")
            out.append(hex[Int(c >> 4)])
            out.append(hex[Int(c & 15)])
        }
    }
    return out
}

print(encode("http://foo bar/"))
print(encode("Hello, World! ~-._*'()+ é€"))
