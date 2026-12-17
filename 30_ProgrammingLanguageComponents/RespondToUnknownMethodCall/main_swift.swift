// Rosetta Code: Respond to an unknown method call - https://rosettacode.org/wiki/Respond_to_an_unknown_method_call
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Swift's @dynamicMemberLookup answers any member the type does not define; @dynamicCallable makes the result callable.
@dynamicCallable
struct Unknown {
    let name: String
    func dynamicallyCall(withArguments args: [String]) {
        print("tried to handle unknown method \(name)")
        if !args.isEmpty {
            print("it had arguments: ('\(args.joined(separator: "', '"))'\(args.count == 1 ? "," : ""))")
        }
    }
}

@dynamicMemberLookup
struct Example {
    func foo() { print("this is foo") }
    func bar() { print("this is bar") }
    subscript(dynamicMember name: String) -> Unknown { Unknown(name: name) }
}

let example = Example()
example.foo()
example.bar()
example.grill()
example.ding("dong")
