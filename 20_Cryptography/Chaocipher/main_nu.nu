# Rosetta Code: Chaocipher - https://rosettacode.org/wiki/Chaocipher
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

# permu: the suffix from num moves to the front, the prefix follows unchanged.
def permu [alp: list<string>, num: int] {
    ($alp | skip $num) | append ($alp | take $num)
}

def scramble-l [l: list<string>] {
    [($l | get 0)] | append ($l | skip 2 | take 12) | append [($l | get 1)] | append ($l | skip 14)
}

def scramble-r [r: list<string>] {
    ($r | skip 1 | take 2) | append ($r | skip 4 | take 11) | append [($r | get 3)] | append ($r | skip 15) | append [($r | get 0)]
}

def do-chao [msg: string, lalpha: string, ralpha: string, en: int, show: int] {
    mut l = ($lalpha | split chars)
    mut r = ($ralpha | split chars)
    mut out = ""
    if $show == 1 {
        print ("" | fill --character "=" --width 54)
        print $"          left:('' | fill --width 21)right: "
        print ("" | fill --character "=" --width 54)
        print $"($l | str join) ($r | str join)\n"
    }
    for ch in ($msg | split chars) {
        if $en == 1 {
            let n = ($r | enumerate | where item == $ch | first | get index)
            $l = (permu $l $n)
            $r = (permu $r $n)
            $out = $out + ($l | first)
        } else {
            let n = ($l | enumerate | where item == $ch | first | get index)
            $r = (permu $r $n)
            $l = (permu $l $n)
            $out = $out + ($r | first)
        }
        $l = (scramble-l $l)
        $r = (scramble-r $r)
        if $show == 1 {
            print $"($l | str join) ($r | str join)"
        }
    }
    $out
}

let lalpha = "HXUCZVAMDSLKPEFJRIGTWOBNYQ"
let ralpha = "PTLNBQDEOYSFAVZKGJRIHWXUMC"
let msg = "WELLDONEISBETTERTHANWELLSAID"
print $"L: ($lalpha)"
print $"R: ($ralpha)"
print $"I: ($msg)"
let cipher = (do-chao $msg $lalpha $ralpha 1 0)
print $"O: ($cipher)\n"
do-chao $msg $lalpha $ralpha 1 1 | ignore
print ""
print $"D: (do-chao $cipher $lalpha $ralpha 0 0)"
