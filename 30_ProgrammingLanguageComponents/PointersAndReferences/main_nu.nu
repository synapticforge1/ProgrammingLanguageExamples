# Rosetta Code: Pointers and references - https://rosettacode.org/wiki/Pointers_and_references
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Nu has no pointers or shared references: values are immutable, so the program passes the value into a closure and back, and a record "cell" is replaced rather than changed. Task text: GFDL 1.3. See ATTRIBUTION.md.
def foo [s: string] { print $s }

let d = {value: 10}
print $d.value

let b = [{|s| foo $s }] # a closure in a list
do ($b | get 0) "foo"

# No reference exists: a "pointer" is a record naming the cell it reaches in a store
mut store = {var: 3, other: 7}
mut pointer = "var"
print $"var = ($store.var), *pointer = ($store | get $pointer)"
$store = ($store | update $pointer 42)
print $"after *pointer = 42: var = ($store.var)"
$pointer = "other"
print $"pointer rebound to other: *pointer = ($store | get $pointer)"

let array = [1 2 3 7]
let offset = 3 # an index plays the pointer offset
print $"element 4 through an array pointer: ($array | get $offset)"

# An alias of an immutable value cannot see later changes; the same cell name does
mut cells = {x: 0}
let alias = "x"
$cells = ($cells | update x 5)
print $"alias of an object sees the change: ($cells | get $alias)"

mut arr = [1 2 3]
$arr = ($arr | update 0 99)
let copy = $arr
$arr = ($arr | update 1 77)
print $"arr = ($arr | str join ' '), alias = ($arr | str join ' '), copy = ($copy | str join ' ')"

let nothing = null
print $"pointer is null: ($nothing == null)"
