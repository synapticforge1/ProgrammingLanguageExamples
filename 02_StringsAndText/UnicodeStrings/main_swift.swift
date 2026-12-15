// Rosetta Code: Unicode strings - https://rosettacode.org/wiki/Unicode_strings
// Adapted from the Rosetta Code Swift solution (GFDL 1.3), reduced to the shared demonstration (last code point of abcdé): only its Unicode idiom remains, the page's discussion examples are left out. See ATTRIBUTION.md.
let u = "abcdé"
print(u.unicodeScalars.last!.value)
