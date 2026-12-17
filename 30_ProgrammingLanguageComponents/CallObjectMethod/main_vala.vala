// Rosetta Code: Call an object method - https://rosettacode.org/wiki/Call_an_object_method
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class MyClass : Object {
    public void instance_method (string s) {
        print ("%s\n", s);
    }

    public static void static_method (string s) {
        print ("%s\n", s);
    }
}

void main () {
    var mc = new MyClass ();
    mc.instance_method ("Hello instance world!");
    MyClass.static_method ("Hello static world!");
}
