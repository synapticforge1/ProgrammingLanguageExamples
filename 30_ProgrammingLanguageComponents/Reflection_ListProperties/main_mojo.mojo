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
# reference to each field of a value, and a comptime for loop visits them, so the stored
# properties are listed by reflection, not by hand. Mojo has no inheritance and no computed properties, so the base
# class fields are plain fields of Example, and prop3 and prop4 are methods: methods cannot be listed by reflection,
# so those two are added by hand after the reflected ones.
# Changed (D102): the list is sorted by name (a leading underscore does not count), as in the other languages.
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

def line(name: String, value: String) -> String:
    var pad = String("")
    for _ in range(13 - name.byte_length()):
        pad += " "
    return name + pad + " -> " + value

def before(a: String, b: String) -> Bool:
    return a.lstrip("_") < b.lstrip("_")

def main():
    var example = Example("abc", 1, "inherited public value")
    comptime r = reflect[Example]
    var lines = List[String]()
    var names = materialize[r.field_names()]()
    comptime for i in range(r.field_count()):
        ref v = r.field_ref[i](example)
        comptime if conforms_to(type_of(v), Writable):
            lines.append(line(String(names[i]), String(v)))
    lines.append(line("prop3", example.prop3()))
    lines.append(line("prop4", example.prop4()))
    sort(lines, before)
    for l in lines:
        print(l)
