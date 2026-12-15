# Rosetta Code: Memory allocation - https://rosettacode.org/wiki/Memory_allocation
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu values are reference counted and freed automatically; "mut ints = null" drops the list, as del does in Python.
mut ints = (0..<10 | each {|i| $i * $i })
print $"heap: 10 ints filled with i*i, sum = ($ints | math sum)"

$ints = ($ints | append 100)
print $"heap: grown to ($ints | length) ints, last = ($ints | last), sum = ($ints | math sum)"

mut zeroed = (0..<10 | each {|i| 0 })
print $"heap: zeroed 10 ints, sum = ($zeroed | math sum)"

let fixed = (0..<10 | each {|i| $i * 3 })
print $"stack: 10 ints filled with i*3, sum = ($fixed | math sum)"

$ints = null
$zeroed = null
print "released"
