# Rosetta Code: Variables - https://rosettacode.org/wiki/Variables
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def show [e1, e2: float, e3: bool, e4: string] {
    let b = if $e3 { "True" } else { "False" }
    print $"($e1) ($e2 | into string --decimals 1) ($b) ($e4)"
}

mut example1: any = 3
let example2 = 3.0
let example3 = true
let example4 = "hello"
show $example1 $example2 $example3 $example4

$example1 = "goodbye"
show $example1 $example2 $example3 $example4
