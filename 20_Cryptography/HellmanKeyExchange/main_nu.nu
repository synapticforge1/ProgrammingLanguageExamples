# Original example from this collection (not a Rosetta Code task): HellmanKeyExchange
# Transliterated from main_py.py.
def mod-pow [base: int, exp: int, mod: int] {
    mut res = 1
    mut b = $base mod $mod
    mut e = $exp
    while $e > 0 {
        if ($e mod 2) == 1 { $res = ($res * $b) mod $mod }
        $b = ($b * $b) mod $mod
        $e = $e // 2
    }
    $res
}

# Publicly shared prime (p) and generator (g)
let p = 23
let g = 5

# Alice's private key (a) and public key (A = g^a mod p)
let a_private = 6
let a_public = (mod-pow $g $a_private $p)

# Bob's private key (b) and public key (B = g^b mod p)
let b_private = 15
let b_public = (mod-pow $g $b_private $p)

# Alice calculates s = B^a mod p, Bob calculates s = A^b mod p
let alice_secret = (mod-pow $b_public $a_private $p)
let bob_secret = (mod-pow $a_public $b_private $p)

print $"Alice's Secret: ($alice_secret)"
print $"Bob's Secret: ($bob_secret)"
