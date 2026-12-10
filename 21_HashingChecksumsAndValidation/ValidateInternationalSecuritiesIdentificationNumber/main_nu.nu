# Rosetta Code: Validate International Securities Identification Number - https://rosettacode.org/wiki/Validate_International_Securities_Identification_Number
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def check-isin [a: string] {
    let chars = ($a | split chars)
    if ($chars | length) != 12 { return false }
    mut s = []
    mut i = 0
    for ch in $chars {
        let c = ($ch | into binary | into int)
        if $c >= 48 and $c <= 57 {
            if $i < 2 { return false }
            $s = ($s | append ($c - 48))
        } else if $c >= 65 and $c <= 90 {
            if $i == 11 { return false }
            let k = $c - 55
            $s = ($s | append [($k // 10) ($k mod 10)])
        } else {
            return false
        }
        $i += 1
    }

    mut v = 0
    let n = ($s | length)
    for idx in 0..<$n {
        let d = ($s | get $idx)
        if (($n - 1 - $idx) mod 2) == 1 {
            let k = 2 * $d
            $v += (if $k > 9 { $k - 9 } else { $k })
        } else {
            $v += $d
        }
    }
    ($v mod 10) == 0
}

let tests = ["US0378331005" "US0373831005" "U50378331005" "US03378331005" "AU0000XVGZA3" "AU0000VXGZA3" "FR0000988040"]
let shown = ($tests | each {|t| if (check-isin $t) { "True" } else { "False" } } | str join ", ")
print $"[($shown)]"
