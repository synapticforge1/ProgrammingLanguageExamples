// Rosetta Code: Sort an outline at every level - https://rosettacode.org/wiki/Sort_an_outline_at_every_level
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
[Compact]
class Node {
    public string text;
    public int level;
    public int parent;
    public Node(string text, int level, int parent) {
        this.text = text;
        this.level = level;
        this.parent = parent;
    }
}

// like the Python split_line: all-blank lines give (line, " ")
void split_line(string line, out string blank, out string content) {
    for (int i = 0; i < line.length; i++) {
        if (line[i] != ' ' && line[i] != '\t') {
            blank = line.substring(0, i);
            content = line.substring(i);
            return;
        }
    }
    blank = line;
    content = " ";
}

// returns null and fills err on a bad outline
Node[]? parse(string text, out string indent, out string err) {
    err = "";
    string[] lines = text.split("\n");
    indent = "    ";
    foreach (var l in lines) {
        string b, c;
        split_line(l, out b, out c);
        if (b.length > 0) {
            indent = b;
            break;
        }
    }
    if (indent.contains(" ") && indent.contains("\t")) {
        err = "Mixed tabs and spaces are not allowed";
        return null;
    }
    Node[] nodes = {};
    nodes += new Node("", 0, -1);
    int parent = 0, prev = 0;
    for (int i = 0; i < lines.length; i++) {
        string blank, content;
        split_line(lines[i], out blank, out content);
        int cur = blank.length / indent.length;
        if (cur * indent.length != blank.length) {
            err = "Invalid indentation on line %d".printf(i);
            return null;
        }
        if (cur > prev) {
            parent = i;
        } else if (cur < prev) {
            parent = -1;
            for (int k = nodes.length - 1; k >= 0; k--) {
                if (nodes[k].level == cur) {
                    parent = k;
                    break;
                }
            }
        }
        prev = cur;
        nodes += new Node(content, cur + 1, parent);
    }
    return nodes;
}

// mode: 0 as given, 1 ascending, 2 descending
void render(Node[] nodes, string indent, int n, int mode, StringBuilder sb) {
    for (int i = 0; i < nodes[n].level; i++)
        sb.append(indent);
    sb.append(nodes[n].text);
    sb.append("\n");
    int[] kids = {};
    for (int i = 0; i < nodes.length; i++)
        if (nodes[i].parent == n)
            kids += i;
    if (mode != 0) {
        // insertion sort of the child indexes (no libgee available)
        for (int i = 1; i < kids.length; i++) {
            int key = kids[i];
            int j = i - 1;
            while (j >= 0) {
                int c = strcmp(nodes[kids[j]].text, nodes[key].text);
                if (mode == 2) c = -c;
                if (c <= 0) break;
                kids[j + 1] = kids[j];
                j--;
            }
            kids[j + 1] = key;
        }
    }
    foreach (var k in kids)
        render(nodes, indent, k, mode, sb);
}

string text_of(Node[] nodes, string indent, int mode) {
    var sb = new StringBuilder();
    render(nodes, indent, 0, mode, sb);
    return sb.str;
}

void main() {
    string si, ti, ign, err;
    var spaces = parse("\nzeta\n    beta\n    gamma\n        lambda\n        kappa\n        mu\n    delta\nalpha\n    theta\n    iota\n    epsilon", out si, out err);
    var tabs = parse("\nzeta\n\tgamma\n\t\tmu\n\t\tlambda\n\t\tkappa\n\tdelta\n\tbeta\nalpha\n\ttheta\n\tiota\n\tepsilon", out ti, out err);
    print("Given the text containing spaces: %s\n", text_of(spaces, si, 0));
    print("The ascending sorted text is: %s\n", text_of(spaces, si, 1));
    print("The descending sorted text is: %s\n", text_of(spaces, si, 2));
    print("Given the text containing tabs: %s\n", text_of(tabs, ti, 0));
    print("The ascending sorted text is: %s\n", text_of(tabs, ti, 1));
    print("The descending sorted text is: %s\n", text_of(tabs, ti, 2));

    print("Trying to parse the first bad outline:\n");
    if (parse("\nalpha\n    epsilon\n\tiota\n    theta\nzeta\n    beta\n    delta\n    gamma\n    \tkappa\n        lambda\n        mu", out ign, out err) == null)
        print("Error: %s\n", err);
    print("Trying to parse the second bad outline:\n");
    if (parse("\nzeta\n    beta\n   gamma\n        lambda\n         kappa\n        mu\n    delta\nalpha\n    theta\n    iota\n    epsilon", out ign, out err) == null)
        print("Error: %s\n", err);
}
