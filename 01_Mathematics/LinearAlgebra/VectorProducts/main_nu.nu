# Rosetta Code: Vector products - https://rosettacode.org/wiki/Vector_products
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def crossp [a: list<int>, b: list<int>] {
  [
    (($a | get 1) * ($b | get 2) - ($a | get 2) * ($b | get 1))
    (($a | get 2) * ($b | get 0) - ($a | get 0) * ($b | get 2))
    (($a | get 0) * ($b | get 1) - ($a | get 1) * ($b | get 0))
  ]
}

def dotp [a: list<int>, b: list<int>] {
  $a | zip $b | each { |p| $p.0 * $p.1 } | math sum
}

def scalartriplep [a: list<int>, b: list<int>, c: list<int>] {
  dotp $a (crossp $b $c)
}

def vectortriplep [a: list<int>, b: list<int>, c: list<int>] {
  crossp $a (crossp $b $c)
}

def show [v: list<int>] {
  ["(" ($v | str join ", ") ")"] | str join
}

let a = [3 4 5]
let b = [4 3 5]
let c = [-5 -12 -13]
print $"a = (show $a);  b = (show $b);  c = (show $c)"
print $"a . b = (dotp $a $b)"
print $"a x b = (show (crossp $a $b))"
print $"a . \(b x c) = (scalartriplep $a $b $c)"
print $"a x \(b x c) = (show (vectortriplep $a $b $c))"
