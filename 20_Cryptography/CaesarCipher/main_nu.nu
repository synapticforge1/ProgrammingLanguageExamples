# Rosetta Code: Caesar cipher - https://rosettacode.org/wiki/Caesar_cipher
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let lower = "abcdefghijklmnopqrstuvwxyz" | split chars
let upper = "ABCDEFGHIJKLMNOPQRSTUVWXYZ" | split chars

def caesar [s: string, k: int] {
    $s | split chars | each {|c|
        let i = ($lower | enumerate | where item == $c | get index)
        let j = ($upper | enumerate | where item == $c | get index)
        if ($i | is-not-empty) {
            $lower | get ((($i | first) + $k) mod 26)
        } else if ($j | is-not-empty) {
            $upper | get ((($j | first) + $k) mod 26)
        } else {
            $c
        }
    } | str join
}

# The task's own example: key 2 encrypts "HI" to "JK", key 20 encrypts it to "BC".
print (caesar "HI" 2)
print (caesar "HI" 20)

let msg = "The quick brown fox jumped over the lazy dogs"
let enc = caesar $msg 11
print $msg
print $enc
print (caesar $enc (26 - 11))
