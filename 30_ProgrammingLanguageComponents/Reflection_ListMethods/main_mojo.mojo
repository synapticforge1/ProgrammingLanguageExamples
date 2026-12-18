# Rosetta Code: Reflection/List methods - https://rosettacode.org/wiki/Reflection/List_methods
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Note: Mojo 1.2 has std.reflection (type name, field count, field names and types) but no way to list a type's
# methods, no private/protected methods, and no struct inheritance (traits give the "superclass" methods). So the
# type and field data below come from std.reflection, while the method list is a hand-written table; a
# conformance check on the trait and a call of every listed method keep the table honest at compile time.
from std.reflection import reflect


trait MySuperClass:
    def mySuperClassMethod(self):
        ...


struct MyClass(MySuperClass):
    var counter: Int
    var label: String

    def __init__(out self):
        self.counter = 0
        self.label = "x"

    def mySuperClassMethod(self):
        pass

    def myPublicMethod(self):
        pass

    def myInternalMethod(self):
        pass

    def myProtectedMethod(self):
        pass

    def myPrivateMethod(self):
        pass


def method_table() -> List[String]:
    # No Mojo API enumerates methods: this table is maintained by hand.
    var names: List[String] = [
        "myPublicMethod",
        "myInternalMethod",
        "myProtectedMethod",
        "myPrivateMethod",
        "mySuperClassMethod",
    ]
    sort(names)
    return names^


def visibility(name: String) -> String:
    # Mojo has no access control: the underscore naming convention is the only signal.
    if name.startswith("__"):
        return "private"
    if name.startswith("_"):
        return "protected"
    return "public"


def main():
    comptime info = reflect[MyClass]
    var c = MyClass()
    # Each call below fails to compile if the method is missing, matching the table.
    c.myPublicMethod()
    c.myInternalMethod()
    c.myProtectedMethod()
    c.myPrivateMethod()
    c.mySuperClassMethod()

    print("List of methods declared in", info.base_name(), "and its superclasses:")
    print()
    for name in method_table():
        print(name + ", " + visibility(name))
    print()
    print("std.reflection reports", info.field_count(), "fields of", info.name(), ":", info.field_names())
