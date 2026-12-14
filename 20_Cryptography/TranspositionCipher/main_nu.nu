# Original example from this collection (not a Rosetta Code task): TranspositionCipher
# Transliterated from main_py.py.
def encrypt_transposition [key: int, message: string] {
    let clean = ($message | str replace --all " " "" | split chars)
    let rows = ((($clean | length) + $key - 1) // $key)
    let total = $rows * $key
    let padded = ($clean | append (1..$total | each { "X" }) | first $total)
    mut out = ""
    for col in 0..<$key {
        for row in 0..<$rows {
            $out = $out + ($padded | get ($col + $row * $key))
        }
    }
    $out
}

def decrypt_transposition [key: int, ciphertext: string] {
    let chars = ($ciphertext | split chars)
    let n = ($chars | length)
    let rows = (($n + $key - 1) // $key)
    mut grid = (1..$n | each { " " })
    mut idx = 0
    for col in 0..<$key {
        for row in 0..<$rows {
            let index = $col + $row * $key
            if $idx < $n {
                $grid = ($grid | update $index ($chars | get $idx))
                $idx = $idx + 1
            }
        }
    }
    $grid | str join ""
}

let key = 4
let original = "MEETMEATTHEPARK"
let encrypted = (encrypt_transposition $key $original)
let decrypted = (decrypt_transposition $key $encrypted)
print $"Key:       ($key)"
print $"Original:  ($original)"
print $"Encrypted: ($encrypted)"
print $"Decrypted: ($decrypted)"
