# Rosetta Code: Mutual recursion - https://rosettacode.org/wiki/Mutual_recursion
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def F [n: int] { if $n == 0 { 1 } else { $n - (M (F ($n - 1))) } }
def M [n: int] { if $n == 0 { 0 } else { $n - (F (M ($n - 1))) } }

print ("[" + (0..19 | each {|i| F $i } | str join ", ") + "]")
print ("[" + (0..19 | each {|i| M $i } | str join ", ") + "]")
