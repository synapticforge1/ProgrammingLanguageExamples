// Rosetta Code: Variable declaration reset - https://rosettacode.org/wiki/Variable_declaration_reset
// Transliterated from main_go.go (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let s = [1, 2, 2, 3, 4, 4, 5]

// There is no output as 'prev' is created anew each time
// around the loop and set to zero.
for i in 0..<s.count {
    let curr = s[i]
    var prev = 0
    if i > 0 && curr == prev {
        print(i)
    }
    prev = curr
}

// Now 'prev' is created only once and reassigned
// each time around the loop producing the desired output.
var prev = 0
for i in 0..<s.count {
    let curr = s[i]
    if i > 0 && curr == prev {
        print(i)
    }
    prev = curr
}
