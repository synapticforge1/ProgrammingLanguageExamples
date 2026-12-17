# Rosetta Code: Ternary logic - https://rosettacode.org/wiki/Ternary_logic
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# A trit is -1 (FALSE), 0 (MAYBE) or 1 (TRUE): and is the minimum, or the maximum, not the negation.
def t-not [a: int] { -$a }
def t-and [a: int, b: int] { [$a $b] | math min }
def t-or [a: int, b: int] { [$a $b] | math max }
# exclusive-or: the negation of equivalence (the product)
def t-xor [a: int, b: int] { -($a * $b) }

# the operand form pads TRUE to five columns, as the other languages print it
def pad [a: int] { if $a == 1 { "TRUE " } else if $a == -1 { "FALSE" } else { "MAYBE" } }
def res [a: int] { if $a == 1 { "TRUE" } else if $a == -1 { "FALSE" } else { "MAYBE" } }

let values = [-1 1 0]

print ""
print "Trit logical inverse, '~'"
for a in $values { print $"  ~(pad $a) = (res (t-not $a))" }

print ""
print "Trit logical and, '&'"
for a in $values { for b in $values { print $"  (pad $a) & (pad $b) = (res (t-and $a $b))" } }

print ""
print "Trit logical or, '|'"
for a in $values { for b in $values { print $"  (pad $a) | (pad $b) = (res (t-or $a $b))" } }

print ""
print "Trit logical exclusive-or, '^'"
for a in $values { for b in $values { print $"  (pad $a) ^ (pad $b) = (res (t-xor $a $b))" } }
