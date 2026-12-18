# Rosetta Code: Reflection/List properties - https://rosettacode.org/wiki/Reflection/List_properties
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo 1.2 has compile-time reflection in std.reflection: reflect[T] gives the field count, the field names and a
# reference to each field of a value, and a comptime for loop visits them in declaration order, so the stored
# properties are listed by reflection, not by hand. Mojo has no inheritance and no computed properties, so the base
# class fields are plain fields of Example, and prop3 and prop4 are methods: methods cannot be listed by reflection,
# so those two lines are printed by hand after the reflected ones (the output order differs from Python for that reason).
from std.reflection import reflect

struct Example(Copyable):
    var prop1: String
    var prop2: Int
    var base_prop: String
    var _private_prop: String
    var _protected_prop: String

    def __init__(out self, prop1: String, prop2: Int, base_prop: String):
        self.prop1 = prop1
        self.prop2 = prop2
        self.base_prop = base_prop
        self._private_prop = "private value"
        self._protected_prop = "inherited protected value"

    def prop3(self) -> String:
        return "property without backing field"

    def prop4(self) -> String:
        return "delegated value"

def show(name: String, value: String):
    var pad = String("")
    for _ in range(13 - name.byte_length()):
        pad += " "
    print(name + pad, "->", value)

def main():
    var example = Example("abc", 1, "inherited public value")
    comptime r = reflect[Example]
    var names = materialize[r.field_names()]()
    comptime for i in range(r.field_count()):
        ref v = r.field_ref[i](example)
        comptime if conforms_to(type_of(v), Writable):
            show(String(names[i]), String(v))
    show("prop3", example.prop3())
    show("prop4", example.prop4())
