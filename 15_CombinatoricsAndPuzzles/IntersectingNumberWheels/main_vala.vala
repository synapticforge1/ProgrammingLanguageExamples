// Rosetta Code: Intersecting number wheels - https://rosettacode.org/wiki/Intersecting_number_wheels
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Wheel {
    public string[] values;
    public int pos = 0;
}

string next_from (HashTable<string, Wheel> w, string start) {
    string name = start;
    while (true) {
        Wheel wh = w[name];
        string nxt = wh.values[wh.pos];
        wh.pos = (wh.pos + 1) % wh.values.length;
        if (nxt[0] >= '0' && nxt[0] <= '9') {
            return nxt;
        }
        name = nxt;
    }
}

void main () {
    string[] groups = {
        "A: 1 2 3",
        "A: 1 B 2; B: 3 4",
        "A: 1 D D; D: 6 7 8",
        "A: 1 B C; B: 3 4; C: 5 B"
    };
    foreach (string group in groups) {
        print ("Intersecting Number Wheel group:\n  %s\n", group);
        var wheel = new HashTable<string, Wheel> (str_hash, str_equal);
        string first = "";
        foreach (string w in group.split (";")) {
            string[] parts = w.strip ().split (" ");
            string name = parts[0].replace (":", "");
            var wh = new Wheel ();
            string[] values = {};
            for (int i = 1; i < parts.length; i++) {
                values += parts[i];
            }
            wh.values = values;
            wheel[name] = wh;
            if (first == "") {
                first = name;
            }
        }
        var gen = new StringBuilder ();
        for (int i = 0; i < 20; i++) {
            if (i > 0) {
                gen.append (" ");
            }
            gen.append (next_from (wheel, first));
        }
        print ("  Generates:\n    %s ...\n\n", gen.str);
    }
}
