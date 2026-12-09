# Rosetta Code: Sort three variables - https://rosettacode.org/wiki/Sort_three_variables
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def demo [x, y, z] {
    print $"Before: x = ($x); y = ($y); z = ($z)"
    let a = ([$x $y $z] | sort)
    print $"After:  x = ($a | get 0); y = ($a | get 1); z = ($a | get 2)"
}

demo "lions, tigers, and" "bears, oh my!" '(from the "Wizard of OZ")'
demo 77444 (-12) 0
