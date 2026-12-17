// Rosetta Code: Reflection/List methods - https://rosettacode.org/wiki/Reflection/List_methods
// Transliterated from main_kt.kt (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Swift has no run-time listing of methods (Mirror shows stored properties only, D73): MyClass keeps its own method table,
// built inside the class so that it can name the fileprivate and private ones, and the program lists it sorted by name.
// Swift has no protected access: fileprivate stands in for it.
class MySuperClass {
    func mySuperClassMethod() {}
}

class MyClass: MySuperClass {
    func myPublicMethod() {}
    internal func myInternalMethod() {}
    fileprivate func myProtectedMethod() {}
    private func myPrivateMethod() {}

    func methods() -> [(name: String, visibility: String, fn: () -> Void)] {
        return [
            ("mySuperClassMethod", "internal", mySuperClassMethod),
            ("myPublicMethod", "internal", myPublicMethod),
            ("myInternalMethod", "internal", myInternalMethod),
            ("myProtectedMethod", "fileprivate", myProtectedMethod),
            ("myPrivateMethod", "private", myPrivateMethod),
        ]
    }
}

print("List of methods declared in MyClass and its superclasses:\n")
for m in MyClass().methods().sorted(by: { $0.name < $1.name }) {
    print("\(m.name), \(m.visibility)")
}
