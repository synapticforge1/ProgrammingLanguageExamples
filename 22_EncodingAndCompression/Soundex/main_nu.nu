# Rosetta Code: Soundex - https://rosettacode.org/wiki/Soundex
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def get-code [c: string] {
    match $c {
        "B" | "F" | "P" | "V" => "1"
        "C" | "G" | "J" | "K" | "Q" | "S" | "X" | "Z" => "2"
        "D" | "T" => "3"
        "L" => "4"
        "M" | "N" => "5"
        "R" => "6"
        "H" | "W" => "-"
        _ => ""
    }
}

def soundex [s: string] {
    let chars = ($s | str uppercase | split chars)
    mut result = ($chars | first)
    mut prev = (get-code $result)
    mut count = 1
    for ch in ($chars | skip 1) {
        if $count == 4 { break }
        let curr = (get-code $ch)
        if $curr != "" and $curr != "-" and $curr != $prev {
            $result = $result + $curr
            $count = $count + 1
        }
        if $curr != "-" { $prev = $curr }
    }
    ($result | fill --alignment left --character "0" --width 4)
}

let pairs = [
    [Ashcraft A261] [Ashcroft A261] [Gauss G200] [Ghosh G200]
    [Hilbert H416] [Heilbronn H416] [Lee L000] [Lloyd L300]
    [Moses M220] [Pfister P236] [Robert R163] [Rupert R163]
    [Rubin R150] [Tymczak T522] [Soundex S532] [Example E251]
]
for p in $pairs {
    let name = ($p | get 0)
    let code = ($p | get 1)
    let padded = ($name | fill --alignment left --width 9)
    print $"($padded) -> ($code) -> ((soundex $name) == $code)"
}
