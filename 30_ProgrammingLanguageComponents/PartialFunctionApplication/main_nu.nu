# Rosetta Code: Partial function application - https://rosettacode.org/wiki/Partial_function_application
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def partial [f: closure, g: closure] {
    {|x| do $f $g $x }
}

def fs [f: closure, x: list<int>] { $x | each {|a| do $f $a } }

let f1 = {|a| $a * 2 }
let f2 = {|a| $a * $a }

let fsf1 = partial {|g, x| fs $g $x } $f1
let fsf2 = partial {|g, x| fs $g $x } $f2

print ("[" + (do $fsf1 [1 2 3 4] | str join ", ") + "]")
print ("[" + (do $fsf2 [1 2 3 4] | str join ", ") + "]")
