// Rosetta Code: Universal Turing machine - https://rosettacode.org/wiki/Universal_Turing_machine
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
struct Rule {
    public string state;
    public string read;
    public string write;
    public string dir;
    public string next;
}

Rule[] parse_rules(string[] lines) {
    Rule[] rules = {};
    foreach (var l in lines) {
        string[] p = {};
        foreach (var part in l.split(" ")) {
            if (part != "") p += part;
        }
        rules += Rule() { state = p[0], read = p[1], write = p[2], dir = p[3], next = p[4] };
    }
    return rules;
}

void run_utm(string halt, string state, string blank, string[] tape_in, string[] rule_lines) {
    var rules = parse_rules(rule_lines);
    var tape = new Array<string>();
    foreach (var c in tape_in) tape.append_val(c);
    if (tape.length == 0) tape.append_val(blank);
    int pos = 0;
    string st = state;

    while (true) {
        var sb = new StringBuilder();
        sb.append(st + " \t ");
        for (int i = 0; i < tape.length; i++) {
            if (i == pos) sb.append("[" + tape.index(i) + "] ");
            else sb.append(tape.index(i) + " ");
        }
        print("%s\n", sb.str);

        if (st == halt) break;
        int found = -1;
        for (int k = 0; k < rules.length; k++) {
            if (rules[k].state == st && rules[k].read == tape.index(pos)) {
                found = k;
                break;
            }
        }
        if (found < 0) break;
        var rule = rules[found];

        tape.data[pos] = rule.write;
        if (rule.dir == "left") {
            if (pos > 0) pos -= 1;
            else tape.prepend_val(blank);
        }
        if (rule.dir == "right") {
            pos += 1;
            if (pos >= tape.length) tape.append_val(blank);
        }
        st = rule.next;
    }
}

void main() {
    print("incr machine\n\n");
    run_utm("qf", "q0", "B", {"1", "1", "1"}, {"q0 1 1 right q0", "q0 B 1 stay  qf"});

    print("\nbusy beaver\n\n");
    run_utm("halt", "a", "0", {}, {
        "a 0 1 right b",
        "a 1 1 left  c",
        "b 0 1 left  a",
        "b 1 1 right b",
        "c 0 1 left  b",
        "c 1 1 stay  halt"
    });

    print("\nsorting test\n\n");
    run_utm("STOP", "A", "0", "2 2 2 1 2 2 1 2 1 2 1 2 1 2".split(" "), {
        "A 1 1 right A",
        "A 2 3 right B",
        "A 0 0 left  E",
        "B 1 1 right B",
        "B 2 2 right B",
        "B 0 0 left  C",
        "C 1 2 left  D",
        "C 2 2 left  C",
        "C 3 2 left  E",
        "D 1 1 left  D",
        "D 2 2 left  D",
        "D 3 1 right A",
        "E 1 1 left  E",
        "E 0 0 right STOP"
    });
}
