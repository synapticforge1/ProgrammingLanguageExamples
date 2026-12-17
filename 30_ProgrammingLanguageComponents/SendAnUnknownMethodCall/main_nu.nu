# Rosetta Code: Send an unknown method call - https://rosettacode.org/wiki/Send_an_unknown_method_call
# Transliterated from main_jl.jl (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu has no objects: the methods are closures in a record, and the method is looked up by its run-time name.
let example = {
    foo: {|x| 42 + $x }
    bar: {|x| 42 * $x }
}

let name = "foo"
print (do ($example | get $name) 5)
