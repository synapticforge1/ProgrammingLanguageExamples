// Rosetta Code: Send an unknown method call - https://rosettacode.org/wiki/Send_an_unknown_method_call
// Transliterated from main_py.py (the Rosetta Code Swift solution uses Objective-C selectors, which Swift on Linux lacks). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Swift on Linux has no perform(selector): the methods are registered by name in a dictionary and looked up at run time.
class Example {
    func foo(_ x: Int) -> Int { return 42 + x }
}

let example = Example()
let methods: [String: (Int) -> Int] = ["foo": { example.foo($0) }]

let name = "foo"
if let method = methods[name] {
    print(method(5))
}
