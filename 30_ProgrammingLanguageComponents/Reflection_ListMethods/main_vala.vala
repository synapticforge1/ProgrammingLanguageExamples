// Rosetta Code: Reflection/List methods - https://rosettacode.org/wiki/Reflection/List_methods
// Transliterated from main_kt.kt (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// GObject can list a class's properties, signals and interfaces at run time but not its methods (D73): MyClass keeps its
// own method table (built inside the class, so it can name the protected and private methods), listed sorted by name.
class MySuperClass : Object {
    public void my_super_class_method() {}
}

class MyClass : MySuperClass {
    public void my_public_method() {}
    internal void my_internal_method() {}
    protected void my_protected_method() {}
    private void my_private_method() {}

    public string[] methods() {
        return {
            "my_super_class_method, public",
            "my_public_method, public",
            "my_internal_method, internal",
            "my_protected_method, protected",
            "my_private_method, private"
        };
    }
}

void main() {
    string[] lines = new MyClass().methods();
    GLib.qsort_with_data<string>(lines, sizeof(string), (a, b) => GLib.strcmp(a, b));
    print("List of methods declared in MyClass and its superclasses:\n\n");
    foreach (var line in lines) {
        print("%s\n", line);
    }
}
