# Rosetta Code: Reflection/List properties - https://rosettacode.org/wiki/Reflection/List_properties
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu has no classes: the object is a record, its properties are the record's columns, and `columns` lists them at run time.
# There are no private or inherited properties, so all seven sit in one record; the names are sorted.
let example = {
    base_prop: "inherited public value"
    protected_prop: "inherited protected value"
    prop1: "abc"
    prop2: 1
    private_prop: "private value"
    prop3: "property without backing field"
    prop4: "delegated value"
}

for name in ($example | columns | sort) {
    print $"($name | fill --width 13) -> ($example | get $name)"
}
