# Rosetta Code: Write float arrays to a text file - https://rosettacode.org/wiki/Write_float_arrays_to_a_text_file
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Works in work_nu/ (D82); Nu has no printf, so format-g builds C's %g with integer digits; removal retries (Windows can briefly hold a deleted file).
# Windows can briefly hold a deleted file, so removal retries.
def remove-work [] {
    for _ in 1..50 {
        try { rm -r -f work_nu }
        if not ("work_nu" | path exists) { return }
        sleep 20ms
    }
}

# C's %.{prec}g: prec significant digits, trailing zeros dropped, exponent form below 1e-4 or from 10^prec.
def format-g [v: float, prec: int] {
    mut exp = ($v | math log 10 | math floor | into int)
    mut digits = ($v * (10.0 ** ($prec - 1 - $exp)) | math round | into int)
    if $digits >= (10 ** $prec) {
        $digits = ($digits // 10)
        $exp += 1
    }
    let s = ($digits | into string | str trim --right --char '0')
    let rest = ($s | str substring 1..)
    if $exp < -4 or $exp >= $prec {
        let mant = ($s | str substring 0..0) + (if ($rest | is-empty) { "" } else { "." + $rest })
        let a = ($exp | math abs)
        let sign = if $exp < 0 { "-" } else { "+" }
        let pad = if $a < 10 { "0" } else { "" }
        $"($mant)e($sign)($pad)($a)"
    } else if $exp >= 0 {
        let whole = ($digits | into string | str substring 0..$exp)
        let frac = ($digits | into string | str substring ($exp + 1).. | str trim --right --char '0')
        if ($frac | is-empty) { $whole } else { $"($whole).($frac)" }
    } else {
        let zeros = if $exp < -1 { 1..(-$exp - 1) | each { "0" } | str join } else { "" }
        $"0.($zeros)($s)"
    }
}

remove-work
mkdir work_nu

let x = [1.0 2.0 3.0 1e11]
let y = ($x | each {|v| $v | math sqrt })
let lines = (0..3 | each {|i| $"(format-g ($x | get $i) 3)\t(format-g ($y | get $i) 5)" })
$lines | str join "\n" | append "\n" | str join | save work_nu/sqrt.dat

# check: read the file back and print it
print -n (open --raw work_nu/sqrt.dat)
remove-work
