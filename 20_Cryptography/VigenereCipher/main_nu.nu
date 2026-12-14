# Rosetta Code: Vigenère cipher - https://rosettacode.org/wiki/Vigen%C3%A8re_cipher
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const ALPHABET = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"

def vig-shift [message: string, key: string, sign: int] {
    # Uppercase letters only; every other character is discarded.
    let letters = ($message | str uppercase | split chars | where {|c| $c >= "A" and $c <= "Z" } | each {|c| $ALPHABET | str index-of $c })
    let kk = ($key | split chars | each {|c| $ALPHABET | str index-of $c })
    let n = ($kk | length)
    let abc = ($ALPHABET | split chars)
    $letters | enumerate | each {|e|
        let k = ($kk | get ($e.index mod $n))
        let v = ((($e.item + $sign * $k) mod 26) + 26) mod 26
        $abc | get $v
    } | str join ""
}

def encrypt [message: string, key: string] { vig-shift $message $key 1 }
def decrypt [message: string, key: string] { vig-shift $message $key (-1) }

let text = 'Beware the Jabberwock, my son! The jaws that bite, the claws that catch!'
let key = 'VIGENERECIPHER'
let encr = (encrypt $text $key)
let decr = (decrypt $encr $key)
print $text
print $"Encrypted: ($encr)"
print $"Decrypted: ($decr)"
