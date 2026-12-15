# Rosetta Code: String comparison - https://rosettacode.org/wiki/String_comparison
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def show [v: any] {
    if ($v | describe) == "string" { $"'($v)'" } else { $"($v)" }
}

def compare [a: any, b: any] {
    print ""
    if $a < $b { print $"(show $a) is strictly less than (show $b)" }
    if $a <= $b { print $"(show $a) is less than or equal to (show $b)" }
    if $a > $b { print $"(show $a) is strictly greater than (show $b)" }
    if $a >= $b { print $"(show $a) is greater than or equal to (show $b)" }
    if $a == $b { print $"(show $a) is equal to (show $b)" }
    if $a != $b { print $"(show $a) is not equal to (show $b)" }
}

compare "YUP" "YUP"
compare "BALL" "BELL"
compare "24" "123"
compare 24 123
compare 5 5
