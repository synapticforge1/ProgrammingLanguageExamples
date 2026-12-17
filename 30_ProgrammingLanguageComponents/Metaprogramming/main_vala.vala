// Rosetta Code: Metaprogramming - https://rosettacode.org/wiki/Metaprogramming
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Vala has no macros. It has a small conditional preprocessor (#if) and, through GObject, run-time introspection:
// the program lists a class's properties and sets them by name.
public class Person : Object {
    public string name { get; set; default = "Dave"; }
    public int age { get; set; default = 40; }
}

void main() {
#if DEBUG
    print("debug build\n");
#else
    print("release build (the #if DEBUG branch is not compiled)\n");
#endif
    var p = new Person();
    var props = p.get_class().list_properties();
    string[] names = {};
    foreach (var spec in props) names += spec.name;
    // sorted so the order does not depend on GObject's registration order
    for (int i = 0; i < names.length; i++)
        for (int j = i + 1; j < names.length; j++)
            if (strcmp(names[j], names[i]) < 0) { var t = names[i]; names[i] = names[j]; names[j] = t; }
    foreach (var n in names) {
        Value v = Value(p.get_class().find_property(n).value_type);
        p.get_property(n, ref v);
        print("property %s : %s = %s\n", n, v.type_name(), v.strdup_contents());
    }
    p.set_property("age", 41);
    print("age after set_property: %d\n", p.age);
}
