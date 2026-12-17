// Rosetta Code: Undefined values - https://rosettacode.org/wiki/Undefined_values
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Swift forbids using a variable before it is initialised and nil in a non-optional; Any? holds nil for "undefined".
var name: Any? = nil

func check(_ which: String) {
    if name == nil { print("name is undefined at \(which) check") }
}

check("first")
name = "Chocolate"
check("second")
name = nil
check("third")
name = 42
check("fourth")
print("Done")
