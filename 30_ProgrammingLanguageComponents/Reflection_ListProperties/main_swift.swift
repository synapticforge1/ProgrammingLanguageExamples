// Rosetta Code: Reflection/List properties - https://rosettacode.org/wiki/Reflection/List_properties
// Transliterated from main_kt.kt (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Mirror lists the stored properties at run time, each class level on its own (subclass, then superclass); sorted by name.
// Mirror does not show computed properties, so prop3 is missing from the listing.
class BaseExample {
    let baseProp: String
    let protectedProp = "inherited protected value"
    init(baseProp: String) { self.baseProp = baseProp }
}

class Example: BaseExample {
    let prop1: String
    let prop2: Int
    private let privateProp = "private value"
    let prop4 = "delegated value"
    var prop3: String { "property without backing field" }
    init(prop1: String, prop2: Int, baseProp: String) {
        self.prop1 = prop1
        self.prop2 = prop2
        super.init(baseProp: baseProp)
    }
}

let example = Example(prop1: "abc", prop2: 1, baseProp: "inherited public value")
var props: [(String, Any)] = []
var mirror: Mirror? = Mirror(reflecting: example)
while let m = mirror {
    for child in m.children {
        props.append((child.label ?? "?", child.value))
    }
    mirror = m.superclassMirror
}
props.sort { $0.0 < $1.0 }
for (name, value) in props {
    let pad = String(repeating: " ", count: max(0, 13 - name.count))
    print("\(name)\(pad) -> \(value)")
}
