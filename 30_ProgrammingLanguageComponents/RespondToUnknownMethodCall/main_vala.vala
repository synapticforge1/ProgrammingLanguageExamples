// Rosetta Code: Respond to an unknown method call - https://rosettacode.org/wiki/Respond_to_an_unknown_method_call
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Vala has no method-missing hook: an "object" holds a table of names and delegates, and call answers a name not in it.
delegate void Method ();

class Entry {
    public Method run;
    public Entry (owned Method run) {
        this.run = (owned) run;
    }
}

class Example {
    HashTable<string, Entry> methods = new HashTable<string, Entry> (str_hash, str_equal);

    public Example () {
        methods.insert ("foo", new Entry (() => { print ("this is foo\n"); }));
        methods.insert ("bar", new Entry (() => { print ("this is bar\n"); }));
    }

    public void call (string name, string[] args) {
        var e = methods.lookup (name);
        if (e != null) {
            e.run ();
            return;
        }
        print ("tried to handle unknown method %s\n", name);
        if (args.length != 0) {
            print ("it had arguments: ('%s'%s)\n", string.joinv ("', '", args), args.length == 1 ? "," : "");
        }
    }
}

void main () {
    var example = new Example ();
    example.call ("foo", {});
    example.call ("bar", {});
    example.call ("grill", {});
    example.call ("ding", { "dong" });
}
