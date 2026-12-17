# Rosetta Code: Variadic function - https://rosettacode.org/wiki/Variadic_function
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def print-all [...things: string] {
    for x in $things {
        print $x
    }
}

print-all "Mary" "had" "a" "little" "lamb"
let args = ["Rosetta" "Code" "Is" "Awesome!"]
print-all ...$args
