// Rosetta Code: Validate International Securities Identification Number - https://rosettacode.org/wiki/Validate_International_Securities_Identification_Number
// Transliterated from main_c.c (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
func checkIsin(_ a: String) -> Bool {
    let chars = Array(a.utf8)
    if chars.count != 12 { return false }
    var s: [Int] = []
    for (i, c) in chars.enumerated() {
        if c >= 48 && c <= 57 {
            if i < 2 { return false }
            s.append(Int(c) - 48)
        } else if c >= 65 && c <= 90 {
            if i == 11 { return false }
            let k = Int(c) - 55
            s.append(k / 10)
            s.append(k % 10)
        } else {
            return false
        }
    }

    var v = 0
    var i = s.count - 2
    while i >= 0 {
        let k = 2 * s[i]
        v += k > 9 ? k - 9 : k
        i -= 2
    }
    i = s.count - 1
    while i >= 0 {
        v += s[i]
        i -= 2
    }
    return v % 10 == 0
}

let tests = ["US0378331005", "US0373831005", "U50378331005", "US03378331005",
             "AU0000XVGZA3", "AU0000VXGZA3", "FR0000988040"]
print("[" + tests.map { checkIsin(($0)) ? "True" : "False" }.joined(separator: ", ") + "]")
