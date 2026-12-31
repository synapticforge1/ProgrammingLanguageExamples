# Rosetta Code: Substitution cipher - https://rosettacode.org/wiki/Substitution_cipher
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let printable = ("0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ!\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~ \t\n\r" + (char -i 11) + (char -i 12))

# shuffle with the minstd generator (start 1, state = state * 48271 mod 2147483647)
def minstd-shuffle [s: string] {
    mut chars = ($s | split chars)
    mut state = 1
    # Note (Nu 0.118 and later): ranges only count up; one like 4..0 is empty, so an ascending range is reversed.
    for i in (1..(($chars | length) - 1) | reverse) {
        $state = (($state * 48271) mod 2147483647)
        let j = ($state mod ($i + 1))
        let t = ($chars | get $i)
        let u = ($chars | get $j)
        $chars = ($chars | update $i $u | update $j $t)
    }
    $chars | str join
}

def encode [text: string, key: string] {
    let k = ($key | split chars)
    $text | split chars | each {|c| $k | get ($printable | str index-of $c) } | str join
}

def decode [text: string, key: string] {
    let p = ($printable | split chars)
    $text | split chars | each {|c| $p | get ($key | str index-of $c) } | str join
}

let example_key = (minstd-shuffle $printable)
let original = "A simple example."
let encoded = (encode $original $example_key)
let decoded = (decode $encoded $example_key)

print ("The original is: " + $original)
print ("Encoding it with the key: " + $example_key)
print ("Gives: " + $encoded)
print ("Decoding it by the same key gives: " + $decoded)
