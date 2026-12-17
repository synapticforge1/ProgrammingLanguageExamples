// Rosetta Code: Reflection/List properties - https://rosettacode.org/wiki/Reflection/List_properties
// Transliterated from main_kt.kt (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// GObject registers every property of a class, so ObjectClass.list_properties() lists them at run time, inherited ones
// too (GObject spells base_prop as base-prop). The names are sorted.
public class BaseExample : Object {
    public string base_prop { get; construct; }
    public string protected_prop { get; set; default = "inherited protected value"; }
}

public class Example : BaseExample {
    public string prop1 { get; construct; }
    public int prop2 { get; construct; }
    public string private_prop { get; set; default = "private value"; }
    public string prop3 { get { return "property without backing field"; } }
    public string prop4 { get { return "delegated value"; } }
}

void main() {
    var example = (Example) Object.new (typeof (Example),
        "prop1", "abc", "prop2", 1, "base-prop", "inherited public value");
    var names = new string[0];
    foreach (unowned ParamSpec spec in ((ObjectClass) typeof (Example).class_ref ()).list_properties ()) {
        names += spec.name;
    }
    qsort_with_data<string> (names, sizeof (string), (a, b) => strcmp (a, b));
    foreach (var name in names) {
        var spec = ((ObjectClass) typeof (Example).class_ref ()).find_property (name);
        var val = Value (spec.value_type);
        example.get_property (name, ref val);
        string text = spec.value_type == typeof (string) ? val.get_string () : val.get_int ().to_string ();
        print ("%-13s -> %s\n", name, text);
    }
}
