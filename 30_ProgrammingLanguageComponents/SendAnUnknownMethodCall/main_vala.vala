// Rosetta Code: Send an unknown method call - https://rosettacode.org/wiki/Send_an_unknown_method_call
// Transliterated from main_java.java (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Calls the method by its run-time name through a GObject action signal (GLib.Signal.emit_by_name).
public class Example : GLib.Object {
    [Signal (action = true)]
    public virtual signal int foo (int x) {
        return 42 + x;
    }
}

void main () {
    var example = new Example ();
    string name = "foo";
    int result = 0;
    GLib.Signal.emit_by_name (example, name, 5, out result);
    print ("%d\n", result);
}
