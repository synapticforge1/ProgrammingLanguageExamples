# Rosetta Code: String case - https://rosettacode.org/wiki/String_case
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def swapcase [s: string] {
    $s | split chars | each {|c|
        if ($c | str upcase) == $c { $c | str downcase } else { $c | str upcase }
    } | str join
}

def capitalize [s: string] {
    $s | str downcase | str capitalize
}

# like Python's str.title(): a letter after a non-letter starts a word
def title [s: string] {
    $s | split chars | reduce --fold {out: "", prev: false} {|c, acc|
        let a = ($c =~ '^[A-Za-z]$')
        let ch = if $a { if $acc.prev { $c | str downcase } else { $c | str upcase } } else { $c }
        {out: ($acc.out + $ch), prev: $a}
    } | get out
}

# like Python's string.capwords(): capitalize each space-separated word
def capwords [s: string] {
    $s | split row " " | each {|w| capitalize $w } | str join " "
}

let s = "alphaBETA"
print ($s | str upcase)
print ($s | str downcase)
print (swapcase $s)
print (capitalize "fOo bAR")
print (title "fOo bAR")
print (capwords "fOo bAR")
print (title "foo's bar")
print (capwords "foo's bar")
