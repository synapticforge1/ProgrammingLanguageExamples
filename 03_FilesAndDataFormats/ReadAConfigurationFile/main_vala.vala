// Rosetta Code: Read a configuration file - https://rosettacode.org/wiki/Read_a_configuration_file
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Parallel arrays keep insertion order, like the Python dict.
string[] keys;
string[] values;

void put (string key, string value) {
    for (int i = 0; i < keys.length; i++) {
        if (keys[i] == key) {
            values[i] = value;
            return;
        }
    }
    keys += key;
    values += value;
}

void main () {
    put ("Needs Peeling", "true");
    string text;
    try {
        FileUtils.get_contents ("rsc/rosetta.conf", out text);
    } catch (FileError e) {
        print ("Error: Configuration file not found: rsc/rosetta.conf\n");
        return;
    }

    foreach (unowned string raw in text.split ("\n")) {
        string line = raw.strip ();
        if (line.length == 0 || line.has_prefix ("#") || line.has_prefix (";")) {
            continue;
        }

        string key = line;
        string value = "";
        int space = line.index_of_char (' ');
        if (space >= 0) {
            key = line.substring (0, space);
            value = line.substring (space + 1);
        }
        switch (key) {
        case "FULLNAME":
            put ("Full Name", value);
            break;
        case "FAVOURITEFRUIT":
            put ("Favorite Fruit", value);
            break;
        case "NEEDSPEELING":
            put ("Needs Peeling", value);
            break;
        case "SEEDSREMOVED":
            put ("Seeds Removed", value);
            break;
        case "OTHERFAMILY":
            string[] items = {};
            foreach (unowned string s in value.split (",")) {
                items += "'" + s.strip () + "'";
            }
            put ("Other Family", "[" + string.joinv (", ", items) + "]");
            break;
        default:
            print ("Encountered unexpected key %s=%s\n", key, value);
            break;
        }
    }

    for (int i = 0; i < keys.length; i++) {
        print ("%s:\n%s\n\n", keys[i], values[i]);
    }
}
