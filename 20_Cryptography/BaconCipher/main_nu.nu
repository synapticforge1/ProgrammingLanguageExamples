# Rosetta Code: Bacon cipher - https://rosettacode.org/wiki/Bacon_cipher
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Maps successively from 'a' to 'z' plus ' ' (index 26) to denote any non-letter.
const codes = [
    "AAAAA" "AAAAB" "AAABA" "AAABB" "AABAA"
    "AABAB" "AABBA" "AABBB" "ABAAA" "ABAAB"
    "ABABA" "ABABB" "ABBAA" "ABBAB" "ABBBA"
    "ABBBB" "BAAAA" "BAAAB" "BAABA" "BAABB"
    "BABAA" "BABAB" "BABBA" "BABBB" "BBAAA"
    "BBAAB" "BBBAA"
]
const lower = "abcdefghijklmnopqrstuvwxyz"
const upper = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"

def bacon-encode [plain_text: string, message: string] {
    mut et = ""
    for c in ($plain_text | str downcase | split chars) {
        let i = ($lower | str index-of $c)
        $et = $et + (if $i >= 0 { $codes | get $i } else { $codes | get 26 })
    }
    let bits = ($et | split chars)
    mut out = ""
    mut count = 0
    # 'A's to be in lower case, 'B's in upper case
    for c in ($message | str downcase | split chars) {
        if ($lower | str contains $c) {
            if ($bits | get $count) == "A" {
                $out = $out + $c
            } else {
                $out = $out + ($c | str upcase)
            }
            $count = $count + 1
            if $count == ($bits | length) { break }
        } else {
            $out = $out + $c
        }
    }
    $out
}

def bacon-decode [message: string] {
    mut et = ""
    for c in ($message | split chars) {
        if ($lower | str contains $c) {
            $et = $et + "A"
        } else if ($upper | str contains $c) {
            $et = $et + "B"
        }
    }
    let n = ($et | str length)
    mut out = ""
    mut i = 0
    while ($i + 5) <= $n {
        let quintet = ($et | str substring $i..<($i + 5))
        let k = ($codes | enumerate | where item == $quintet | first | get index)
        $out = $out + (if $k == 26 { " " } else { $lower | str substring $k..$k })
        $i = $i + 5
    }
    $out
}

let plain_text = "the quick brown fox jumps over the lazy dog"
let message = ("bacon's cipher is a method of steganography created by francis bacon. "
    + "this task is to implement a program for encryption and decryption of "
    + "plaintext using the simple alphabet of the baconian cipher or some "
    + "other kind of representation of this alphabet (make anything signify anything). "
    + "the baconian alphabet may optionally be extended to encode all lower "
    + "case characters individually and/or adding a few punctuation characters "
    + "such as the space.")
let cipher_text = (bacon-encode $plain_text $message)
print "Cipher text ->"
print $cipher_text
print ""
print "Hidden text ->"
print (bacon-decode $cipher_text)
