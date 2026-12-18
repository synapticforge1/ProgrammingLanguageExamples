// Rosetta Code: Simple database - https://rosettacode.org/wiki/Simple_database
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works on a copy of rsc/simdb.csv in work_vala/ (D82, removed at the end; removal retries because Windows can briefly hold a deleted file). -h help text and Python's repr quoting rules are not reproduced.
const string WORK = "work_vala";
const string DB = "work_vala/simdb.csv";

class Row {
    public string[] f = {};
}

class Args {
    public string command = "pa";
    public string desc = "";
    public string tag = "";
    public string date = "";
    public string[] fkeys = {};
    public string[] fvals = {};
    public bool interactive = false;
}

// ---- CSV (quotes, doubled quotes, commas) ----
GenericArray<Row> parse_csv (string s) {
    var rows = new GenericArray<Row> ();
    var row = new Row ();
    var f = new StringBuilder ();
    bool inq = false;
    bool has_data = false;
    int i = 0;
    while (i < s.length) {
        char c = (char) s[i];
        if (inq) {
            if (c == '"') {
                if (i + 1 < s.length && s[i + 1] == '"') {
                    f.append_c ('"');
                    i++;
                } else {
                    inq = false;
                }
            } else {
                f.append_c (c);
            }
        } else if (c == '"') {
            inq = true;
            has_data = true;
        } else if (c == ',') {
            row.f += f.str;
            f.truncate (0);
            has_data = true;
        } else if (c == '\n' || c == '\r') {
            if (c == '\r' && i + 1 < s.length && s[i + 1] == '\n') {
                i++;
            }
            if (has_data || f.len > 0) {
                row.f += f.str;
                rows.add (row);
            }
            row = new Row ();
            f.truncate (0);
            has_data = false;
        } else {
            f.append_c (c);
            has_data = true;
        }
        i++;
    }
    if (has_data || f.len > 0) {
        row.f += f.str;
        rows.add (row);
    }
    return rows;
}

string csv_line (string[] row) {
    var sb = new StringBuilder ();
    for (int i = 0; i < row.length; i++) {
        if (i > 0) {
            sb.append_c (',');
        }
        string f = row[i];
        if (f.contains (",") || f.contains ("\"") || f.contains ("\r") || f.contains ("\n")) {
            sb.append ("\"");
            sb.append (f.replace ("\"", "\"\""));
            sb.append ("\"");
        } else {
            sb.append (f);
        }
    }
    sb.append_c ('\n');
    return sb.str;
}

string read_text () {
    string text;
    try {
        FileUtils.get_contents (DB, out text);
    } catch (FileError e) {
        return "";
    }
    return text;
}

void write_text (string text) {
    try {
        FileUtils.set_contents (DB, text);
    } catch (FileError e) {
        stderr.printf ("cannot write %s\n", DB);
    }
}

bool db_exists () {
    return FileUtils.test (DB, FileTest.EXISTS);
}

string fld (Row r, int i) {
    return i < r.f.length ? r.f[i] : "";
}

void print_record (Row r) {
    print ("\nDate: %s\nTag: %s\nDesc: %s\nFields: %s\n", fld (r, 3), fld (r, 1), fld (r, 0), fld (r, 2));
}

// ---- commands ----
void do_add (Args a) {
    // a Python dict: a repeated key keeps its first place and takes the last value
    string[] keys = {};
    string[] vals = {};
    for (int i = 0; i < a.fkeys.length; i++) {
        int found = -1;
        for (int j = 0; j < keys.length; j++) {
            if (keys[j] == a.fkeys[i]) {
                found = j;
            }
        }
        if (found >= 0) {
            vals[found] = a.fvals[i];
        } else {
            keys += a.fkeys[i];
            vals += a.fvals[i];
        }
    }
    var fb = new StringBuilder ("{");
    for (int j = 0; j < keys.length; j++) {
        if (j > 0) {
            fb.append (", ");
        }
        fb.append ("'%s': '%s'".printf (keys[j], vals[j]));
    }
    fb.append ("}");
    write_text (read_text () + csv_line ({ a.desc, a.tag, fb.str, a.date }));
    print ("Added record to simdb.csv\n");
}

void do_remove (Args a) {
    if (a.desc == "") {
        print ("Error: -d (description) is required to identify the record to remove.\n");
        return;
    }
    if (!db_exists ()) {
        print ("Database not found.\n");
        return;
    }
    var sb = new StringBuilder ();
    var rows = parse_csv (read_text ());
    for (int i = 0; i < rows.length; i++) {
        if (rows[i].f[0] != a.desc) {
            sb.append (csv_line (rows[i].f));
        }
    }
    write_text (sb.str);
    print ("Removed records matching \"%s\"\n", a.desc);
}

void do_pl () {
    if (!db_exists ()) {
        print ("Database empty or not found.\n");
        return;
    }
    var rows = parse_csv (read_text ());
    if (rows.length > 0) {
        print_record (rows[rows.length - 1]);
    } else {
        print ("No records found.\n");
    }
}

void do_pt (Args a) {
    if (a.tag == "") {
        print ("Error: -t (tag) is required for this command.\n");
        return;
    }
    if (!db_exists ()) {
        print ("Database not found.\n");
        return;
    }
    var rows = parse_csv (read_text ());
    for (int i = 0; i < rows.length; i++) {
        if (rows[i].f.length > 1 && rows[i].f[1] == a.tag) {
            print_record (rows[i]);
        }
    }
}

void do_pa () {
    if (!db_exists ()) {
        print ("Database not found.\n");
        return;
    }
    var recs = new GenericArray<Row> ();
    var rows = parse_csv (read_text ());
    for (int i = 0; i < rows.length; i++) {
        if (rows[i].f.length >= 4) {
            recs.add (rows[i]);
        }
    }
    if (recs.length == 0) {
        print ("No records to display.\n");
        return;
    }
    // insertion sort: stable
    for (int i = 1; i < recs.length; i++) {
        var key = recs[i];
        int j = i - 1;
        while (j >= 0 && strcmp (recs[j].f[3], key.f[3]) > 0) {
            recs[j + 1] = recs[j];
            j--;
        }
        recs[j + 1] = key;
    }
    for (int i = 0; i < recs.length; i++) {
        print_record (recs[i]);
    }
}

// returns false when the session should end
bool run_logic (Args a) {
    switch (a.command) {
    case "exit":
        print ("Exiting...\n");
        return false;
    case "add":
        if (a.date == "") {
            a.date = new DateTime.now_utc ().format ("%Y-%m-%dT%H:%M:%S.000000+00:00");
        }
        do_add (a);
        break;
    case "remove":
        do_remove (a);
        break;
    case "pl":
        do_pl ();
        break;
    case "pt":
        do_pt (a);
        break;
    case "pa":
        do_pa ();
        break;
    }
    return true;
}

Args? parse_args (string[] t) {
    var a = new Args ();
    bool have = false;
    int n = t.length;
    for (int i = 0; i < n; i++) {
        string s = t[i];
        if (s == "-d" || s == "--description") {
            if (i + 1 >= n) {
                return null;
            }
            i++;
            a.desc = t[i];
        } else if (s == "-t" || s == "--tag") {
            if (i + 1 >= n) {
                return null;
            }
            i++;
            a.tag = t[i];
        } else if (s == "-D" || s == "--date") {
            if (i + 1 >= n) {
                return null;
            }
            i++;
            a.date = t[i];
        } else if (s == "-f" || s == "--field") {
            if (i + 2 >= n) {
                return null;
            }
            a.fkeys += t[i + 1];
            a.fvals += t[i + 2];
            i += 2;
        } else if (s == "-i" || s == "--interactive") {
            a.interactive = true;
        } else if (s == "add" || s == "remove" || s == "pl" || s == "pt" || s == "pa" || s == "exit") {
            if (have) {
                return null;
            }
            a.command = s;
            have = true;
        } else {
            return null;
        }
    }
    return a;
}

// shlex.split: whitespace, 'single' and "double" quotes
string[] shlex (string s) {
    string[] res = {};
    var cur = new StringBuilder ();
    bool in_tok = false;
    char q = 0;
    for (int i = 0; i < s.length; i++) {
        char c = (char) s[i];
        if (q != 0) {
            if (c == q) {
                q = 0;
            } else {
                cur.append_c (c);
            }
        } else if (c == '\'' || c == '"') {
            q = c;
            in_tok = true;
        } else if (c == ' ' || c == '\t') {
            if (in_tok) {
                res += cur.str;
                cur.truncate (0);
                in_tok = false;
            }
        } else {
            cur.append_c (c);
            in_tok = true;
        }
    }
    if (in_tok) {
        res += cur.str;
    }
    return res;
}

void start_interactive () {
    print ("--- SimDB Interactive Mode (Type 'exit' to quit) ---\n");
    while (true) {
        print ("\nsimdb> ");
        stdout.flush ();
        string? l = stdin.read_line ();
        if (l == null) {
            break;
        }
        string line = l.strip ();
        if (line == "") {
            continue;
        }
        var a = parse_args (shlex (line));
        if (a == null) {
            stderr.printf ("simdb: invalid arguments\n");
            continue;
        }
        if (!run_logic (a)) {
            break;
        }
    }
}

// Windows can briefly hold a deleted file, so removal retries.
void remove_work () {
    for (int i = 0; i < 50; i++) {
        FileUtils.remove (DB);
        DirUtils.remove (WORK);
        if (!FileUtils.test (WORK, FileTest.EXISTS)) {
            return;
        }
        Thread.usleep (20000);
    }
    FileUtils.remove (DB);
    if (DirUtils.remove (WORK) != 0 && FileUtils.test (WORK, FileTest.EXISTS)) {
        stderr.printf ("cannot remove work_vala\n");
        Process.exit (1);
    }
}

int main (string[] args) {
    remove_work ();
    if (DirUtils.create_with_parents (WORK, 0755) != 0) {
        stderr.printf ("Unable to create work_vala\n");
        return 1;
    }
    try {
        string data;
        FileUtils.get_contents ("rsc/simdb.csv", out data);
        FileUtils.set_contents (DB, data);
    } catch (FileError e) {
        stderr.printf ("%s\n", e.message);
        return 1;
    }
    var a = parse_args (args[1:args.length]);
    if (a != null) {
        if (a.interactive) {
            start_interactive ();
        } else {
            run_logic (a);
        }
    }
    remove_work ();
    return 0;
}
