// Rosetta Code: JSON - https://rosettacode.org/wiki/JSON
// Transliterated from main_java.java (Rosetta Code has no Vala solution; Vala is built with GLib only, so a small parser and writer are hand-made). Task text: GFDL 1.3. See ATTRIBUTION.md.

// One class for every JSON value: an object keeps its keys and values in parallel lists (order kept).
enum JType { NULL, BOOL, INT, REAL, STRING, ARRAY, OBJECT }

class Json {
    public JType type;
    public int64 i = 0;
    public double d = 0;
    public string s = "";
    public Json[] items = {};
    public string[] keys = {};

    public Json (JType type) {
        this.type = type;
    }

    public static Json integer (int64 v) {
        var j = new Json (JType.INT);
        j.i = v;
        return j;
    }

    public static Json string_value (string v) {
        var j = new Json (JType.STRING);
        j.s = v;
        return j;
    }

    public void add (Json v) {
        items += v;
    }

    public void add_key (string key, Json v) {
        keys += key;
        items += v;
    }

    public Json? get_key (string key) {
        for (int k = 0; k < keys.length; k++) {
            if (keys[k] == key) {
                return items[k];
            }
        }
        return null;
    }
}

class Parser {
    string s;
    int pos = 0;

    public Parser (string text) {
        s = text;
    }

    void ws () {
        while (pos < s.length && s[pos].isspace ()) {
            pos++;
        }
    }

    string parse_string () {
        var sb = new StringBuilder ();
        pos++; // opening quote
        while (s[pos] != '"') {
            char c = s[pos++];
            if (c == '\\') {
                c = s[pos++];
                switch (c) {
                case 'n': sb.append_c ('\n'); break;
                case 't': sb.append_c ('\t'); break;
                case 'r': sb.append_c ('\r'); break;
                case 'b': sb.append_c ('\b'); break;
                case 'f': sb.append_c ('\f'); break;
                default: sb.append_c (c); break;
                }
            } else {
                sb.append_c (c);
            }
        }
        pos++; // closing quote
        return sb.str;
    }

    public Json parse_value () {
        ws ();
        if (s[pos] == '{') {
            var obj = new Json (JType.OBJECT);
            pos++;
            ws ();
            if (s[pos] == '}') {
                pos++;
                return obj;
            }
            while (true) {
                ws ();
                string key = parse_string ();
                ws ();
                pos++; // ':'
                obj.add_key (key, parse_value ());
                ws ();
                if (s[pos++] == '}') {
                    return obj;
                }
            }
        } else if (s[pos] == '[') {
            var arr = new Json (JType.ARRAY);
            pos++;
            ws ();
            if (s[pos] == ']') {
                pos++;
                return arr;
            }
            while (true) {
                arr.add (parse_value ());
                ws ();
                if (s[pos++] == ']') {
                    return arr;
                }
            }
        } else if (s[pos] == '"') {
            return Json.string_value (parse_string ());
        } else if (s.substring (pos).has_prefix ("true")) {
            pos += 4;
            var b = new Json (JType.BOOL);
            b.i = 1;
            return b;
        } else if (s.substring (pos).has_prefix ("false")) {
            pos += 5;
            return new Json (JType.BOOL);
        } else if (s.substring (pos).has_prefix ("null")) {
            pos += 4;
            return new Json (JType.NULL);
        }
        int start = pos;
        bool real = false;
        while (pos < s.length && "+-0123456789.eE".index_of_char (s[pos]) >= 0) {
            if (s[pos] == '.' || s[pos] == 'e' || s[pos] == 'E') {
                real = true;
            }
            pos++;
        }
        string t = s.substring (start, pos - start);
        if (real) {
            var r = new Json (JType.REAL);
            r.d = double.parse (t);
            return r;
        }
        return Json.integer (int64.parse (t));
    }
}

string quote (string s) {
    var sb = new StringBuilder ("\"");
    for (int k = 0; k < s.length; k++) {
        char c = s[k];
        switch (c) {
        case '"': sb.append ("\\\""); break;
        case '\\': sb.append ("\\\\"); break;
        case '\n': sb.append ("\\n"); break;
        case '\t': sb.append ("\\t"); break;
        case '\r': sb.append ("\\r"); break;
        default: sb.append_c (c); break;
        }
    }
    sb.append ("\"");
    return sb.str;
}

string to_json (Json j) {
    switch (j.type) {
    case JType.NULL:
        return "null";
    case JType.BOOL:
        return j.i != 0 ? "true" : "false";
    case JType.INT:
        return j.i.to_string ();
    case JType.REAL:
        return j.d.to_string ();
    case JType.STRING:
        return quote (j.s);
    case JType.ARRAY:
        var sb = new StringBuilder ("[");
        for (int k = 0; k < j.items.length; k++) {
            if (k > 0) {
                sb.append (",");
            }
            sb.append (to_json (j.items[k]));
        }
        sb.append ("]");
        return sb.str;
    default:
        var sb = new StringBuilder ("{");
        for (int k = 0; k < j.items.length; k++) {
            if (k > 0) {
                sb.append (",");
            }
            sb.append (quote (j.keys[k]));
            sb.append (":");
            sb.append (to_json (j.items[k]));
        }
        sb.append ("}");
        return sb.str;
    }
}

void main () {
    // Build a new data structure and serialize it.
    var sample = new Json (JType.OBJECT);
    var blue = new Json (JType.ARRAY);
    blue.add (Json.integer (1));
    blue.add (Json.integer (2));
    sample.add_key ("blue", blue);
    sample.add_key ("ocean", Json.string_value ("water"));
    print ("%s\n", to_json (sample));

    // Load a JSON string into the data structure.
    Json data = new Parser ("{ \"foo\": 1, \"bar\": [10, \"apples\"] }").parse_value ();
    print ("foo = %s\n", data.get_key ("foo").i.to_string ());
    print ("bar = %s\n", to_json (data.get_key ("bar")));
}
