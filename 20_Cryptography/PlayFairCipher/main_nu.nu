# Rosetta Code: Playfair cipher - https://rosettacode.org/wiki/Playfair_cipher
# Transliterated from main_go.go (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Build the 5x5 table as a flat list of 25 letters: keyword first, then the alphabet.
# no_q = true leaves Q out of the table; otherwise J is left out (J = I).
def build-table [keyword: string, no_q: bool] {
    let skip = if $no_q { "Q" } else { "J" }
    (($keyword | str upcase) + "ABCDEFGHIJKLMNOPQRSTUVWXYZ")
    | split chars
    | where {|c| $c >= "A" and $c <= "Z" and $c != $skip }
    | uniq
}

# Upper case letters only, X between doubled letters, padded to an even length.
def clean-text [text: string, no_q: bool] {
    mut out = []
    mut prev = ""
    for raw in ($text | str upcase | split chars) {
        mut c = $raw
        if $c < "A" or $c > "Z" or ($c == "Q" and $no_q) { continue }
        if $c == "J" and (not $no_q) { $c = "I" }
        if $c == $prev { $out = ($out | append "X") }
        $out = ($out | append $c)
        $prev = $c
    }
    if ($out | length) mod 2 == 1 {
        # Dangling letter at end so add another letter to complete digram.
        $out = ($out | append (if ($out | last) != "X" { "X" } else { "Z" }))
    }
    $out
}

# Encrypt (shift 1) or decrypt (shift 4, that is -1 mod 5) one digram.
def crypt-pair [table: list<string>, a: string, b: string, shift: int] {
    let pa = ($table | enumerate | where item == $a | first | get index)
    let pb = ($table | enumerate | where item == $b | first | get index)
    let row1 = $pa // 5
    let col1 = $pa mod 5
    let row2 = $pb // 5
    let col2 = $pb mod 5
    if $row1 == $row2 {
        ($table | get ($row1 * 5 + (($col1 + $shift) mod 5))) + ($table | get ($row2 * 5 + (($col2 + $shift) mod 5)))
    } else if $col1 == $col2 {
        ($table | get ((($row1 + $shift) mod 5) * 5 + $col1)) + ($table | get ((($row2 + $shift) mod 5) * 5 + $col2))
    } else {
        ($table | get ($row1 * 5 + $col2)) + ($table | get ($row2 * 5 + $col1))
    }
}

def encode [table: list<string>, plain: string, no_q: bool] {
    clean-text $plain $no_q | chunks 2
    | each {|p| crypt-pair $table ($p | get 0) ($p | get 1) 1 }
    | str join " "
}

def decode [table: list<string>, cipher: string] {
    $cipher | split row " "
    | each {|p| let l = ($p | split chars); crypt-pair $table ($l | get 0) ($l | get 1) 4 }
    | str join " "
}

# Fixed input (the task's example); J = I.
let no_q = false
let table = (build-table "Playfair example" $no_q)
print "The table to be used is :\n"
for row in ($table | chunks 5) { print ($row | str join " ") }
let encoded = (encode $table "Hide the gold in...the TREESTUMP!!!" $no_q)
print $"\nEncoded text is : ($encoded)"
print $"Decoded text is : (decode $table $encoded)"
