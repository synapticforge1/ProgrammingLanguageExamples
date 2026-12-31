# Rosetta Code: RSA code - https://rosettacode.org/wiki/RSA_code
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu integers are 64-bit, so this file holds the minimal big-number arithmetic the task needs: a 160-bit unsigned
# number (5 x 32-bit limbs in a list, least significant first) with add, subtract, compare, multiply and divide by a
# small number, and modular multiplication by double-and-add (n is 143 bits, so every sum stays below 2^144).
const BASE = 4294967296

def zero [] { [0 0 0 0 0] }

# x * m + a
def mul-small-add [x: list<int>, m: int, a: int] {
    mut r = $x
    mut carry = $a
    for i in 0..4 {
        let t = ($x | get $i) * $m + $carry
        $r = ($r | update $i ($t mod $BASE))
        $carry = ($t // $BASE)
    }
    $r
}

# {q, rem}: x / m and x mod m
def div-small [x: list<int>, m: int] {
    mut q = $x
    mut rem = 0
    # Note (Nu 0.118 and later): ranges only count up; one like 4..0 is empty, so an ascending range is reversed.
    for i in (0..4 | reverse) {
        let t = $rem * $BASE + ($x | get $i)
        $q = ($q | update $i ($t // $m))
        $rem = ($t mod $m)
    }
    {q: $q, rem: $rem}
}

def is-zero [x: list<int>] { $x | all {|v| $v == 0 } }

def cmp-big [a: list<int>, b: list<int>] {
    for i in (0..4 | reverse) {
        let x = ($a | get $i)
        let y = ($b | get $i)
        if $x != $y { return (if $x < $y { -1 } else { 1 }) }
    }
    0
}

def add-big [a: list<int>, b: list<int>] {
    mut r = $a
    mut carry = 0
    for i in 0..4 {
        let t = ($a | get $i) + ($b | get $i) + $carry
        $r = ($r | update $i ($t mod $BASE))
        $carry = ($t // $BASE)
    }
    $r
}

def sub-big [a: list<int>, b: list<int>] {
    mut r = $a
    mut borrow = 0
    for i in 0..4 {
        mut t = ($a | get $i) - ($b | get $i) - $borrow
        if $t < 0 { $t = $t + $BASE; $borrow = 1 } else { $borrow = 0 }
        $r = ($r | update $i $t)
    }
    $r
}

def add-mod [a: list<int>, b: list<int>, n: list<int>] {
    let s = (add-big $a $b)
    if (cmp-big $s $n) >= 0 { sub-big $s $n } else { $s }
}

def mul-mod [a: list<int>, b: list<int>, n: list<int>] {
    mut r = (zero)
    for i in (0..143 | reverse) {
        $r = (add-mod $r $r $n)
        let limb = ($b | get ($i // 32))
        if (($limb // (2 ** ($i mod 32))) mod 2) == 1 { $r = (add-mod $r $a $n) }
    }
    $r
}

def pow-mod [base: list<int>, exp: list<int>, n: list<int>] {
    mut b = $base
    mut ex = $exp
    mut result = (mul-small-add (zero) 1 1)
    while not (is-zero $ex) {
        let dm = (div-small $ex 2)
        if $dm.rem == 1 { $result = (mul-mod $result $b $n) }
        $b = (mul-mod $b $b $n)
        $ex = $dm.q
    }
    $result
}

def parse-dec [s: string] {
    mut r = (zero)
    for c in ($s | split chars) { $r = (mul-small-add $r 10 ($c | into int)) }
    $r
}

def to-dec [v: list<int>] {
    mut x = $v
    mut digits = ""
    loop {
        let dm = (div-small $x 10)
        $digits = ($dm.rem | into string) + $digits
        $x = $dm.q
        if (is-zero $x) { break }
    }
    $digits
}

def show [label: string, value: string] {
    print $"($label | fill -w 24) ($value)"
}

let n = (parse-dec "9516311845790656153499716760847001433441357") # p*q = modulus
let e = (parse-dec "65537")
let d = (parse-dec "5617843187844953170308463622230283376298685")

let message = "Rosetta Code!"
show "message" $message

let bytes = ($message | split chars | each {|c| $c | into binary | into int })
let hex = ($bytes | each {|b| ($b | format number).lowerhex | str replace "0x" "" | fill -a right -c "0" -w 2 } | str join)
show "hex data" $"b'($hex)'"

mut pt = (zero)
for b in $bytes { $pt = (mul-small-add $pt 256 $b) }
show "plain text integer" (to-dec $pt)
if (cmp-big $pt $n) > 0 { error make {msg: "plain text too large for key"} }

let ct = (pow-mod $pt $e $n)
show "encrypted text integer" (to-dec $ct)

let dt = (pow-mod $ct $d $n)
show "decrypted text integer" (to-dec $dt)

mut x = $dt
mut out = []
while not (is-zero $x) {
    let dm = (div-small $x 256)
    $out = ($out | prepend $dm.rem)
    $x = $dm.q
}
show "message" ($out | each {|b| char -i $b } | str join)
