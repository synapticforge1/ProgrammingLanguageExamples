// Rosetta Code: Sort an outline at every level - https://rosettacode.org/wiki/Sort_an_outline_at_every_level
// Transliterated from main_go.go (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio, std.algorithm, std.array, std.string, std.conv;

struct Node {
    string text;
    int level;
    int parent;
}

struct Outline {
    Node[] nodes;
    string indent = "    ";
    string error;
}

// like the Python split_line: all-blank lines give (line, " ")
void splitLine(string line, out string blank, out string content) {
    foreach (i, ch; line) {
        if (ch != ' ' && ch != '\t') {
            blank = line[0 .. i];
            content = line[i .. $];
            return;
        }
    }
    blank = line;
    content = " ";
}

Outline parse(string text) {
    Outline o;
    auto lines = text.split("\n");
    foreach (l; lines) {
        string blank, content;
        splitLine(l, blank, content);
        if (blank.length > 0) {
            o.indent = blank;
            break;
        }
    }
    if (o.indent.canFind(' ') && o.indent.canFind('\t')) {
        o.error = "Mixed tabs and spaces are not allowed";
        return o;
    }
    o.nodes ~= Node("", 0, -1);
    int parent = 0, prev = 0;
    foreach (i, l; lines) {
        string blank, content;
        splitLine(l, blank, content);
        int cur = cast(int)(blank.length / o.indent.length);
        if (cur * o.indent.length != blank.length) {
            o.error = "Invalid indentation on line " ~ i.to!string;
            return o;
        }
        if (cur > prev) {
            parent = cast(int) i;
        } else if (cur < prev) {
            parent = -1;
            foreach_reverse (k, n; o.nodes) {
                if (n.level == cur) {
                    parent = cast(int) k;
                    break;
                }
            }
        }
        prev = cur;
        o.nodes ~= Node(content, cur + 1, parent);
    }
    return o;
}

// mode: 0 as given, 1 ascending, 2 descending
void render(ref const Outline o, int n, int mode, ref Appender!string sb) {
    foreach (i; 0 .. o.nodes[n].level)
        sb.put(o.indent);
    sb.put(o.nodes[n].text);
    sb.put("\n");
    int[] kids;
    foreach (i, c; o.nodes)
        if (c.parent == n)
            kids ~= cast(int) i;
    if (mode == 1)
        kids.sort!((a, b) => o.nodes[a].text < o.nodes[b].text, SwapStrategy.stable);
    else if (mode == 2)
        kids.sort!((a, b) => o.nodes[a].text > o.nodes[b].text, SwapStrategy.stable);
    foreach (k; kids)
        render(o, k, mode, sb);
}

string str(ref const Outline o, int mode) {
    auto sb = appender!string;
    render(o, 0, mode, sb);
    return sb[];
}

void main() {
    auto spaces = parse("\nzeta\n    beta\n    gamma\n        lambda\n        kappa\n        mu\n    delta\nalpha\n    theta\n    iota\n    epsilon");
    auto tabs = parse("\nzeta\n\tgamma\n\t\tmu\n\t\tlambda\n\t\tkappa\n\tdelta\n\tbeta\nalpha\n\ttheta\n\tiota\n\tepsilon");
    writefln("Given the text containing spaces: %s", spaces.str(0));
    writefln("The ascending sorted text is: %s", spaces.str(1));
    writefln("The descending sorted text is: %s", spaces.str(2));
    writefln("Given the text containing tabs: %s", tabs.str(0));
    writefln("The ascending sorted text is: %s", tabs.str(1));
    writefln("The descending sorted text is: %s", tabs.str(2));

    writeln("Trying to parse the first bad outline:");
    auto bad1 = parse("\nalpha\n    epsilon\n\tiota\n    theta\nzeta\n    beta\n    delta\n    gamma\n    \tkappa\n        lambda\n        mu");
    if (bad1.error.length) writeln("Error: " ~ bad1.error);
    writeln("Trying to parse the second bad outline:");
    auto bad2 = parse("\nzeta\n    beta\n   gamma\n        lambda\n         kappa\n        mu\n    delta\nalpha\n    theta\n    iota\n    epsilon");
    if (bad2.error.length) writeln("Error: " ~ bad2.error);
}
