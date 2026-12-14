// Rosetta Code: Tree from nesting levels - https://rosettacode.org/wiki/Tree_from_nesting_levels
// Transliterated from main_py.py (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Python's pprint (width 9) is reproduced by format().
import std.stdio;
import std.algorithm : map;
import std.array : array, replicate, replace;
import std.conv : to;
import std.string : join;

class Node
{
    bool leaf;
    int val;
    Node[] kids;
    this(bool leaf, int val) { this.leaf = leaf; this.val = val; }
}

// Python's to_tree: returns the index reached and the list built.
size_t toTree(const int[] x, size_t index, int depth, out Node node)
{
    auto soFar = new Node(false, 0);
    while (index < x.length)
    {
        int t = x[index];
        if (t == depth)
        {
            soFar.kids ~= new Node(true, t);
        }
        else if (t > depth)
        {
            Node deeper;
            index = toTree(x, index, depth + 1, deeper);
            soFar.kids ~= deeper;
        }
        else
        {
            index -= 1;
            break;
        }
        index += 1;
    }
    node = soFar;
    return index;
}

string repr(Node n)
{
    if (n.leaf) return n.val.to!string;
    return "[" ~ n.kids.map!(k => repr(k)).array.join(", ") ~ "]";
}

// pprint's _format with width 9
string format(Node n, int indent, int allow)
{
    string r = repr(n);
    if (n.leaf || n.kids.length == 0 || cast(int) r.length <= 9 - indent - allow) return r;
    string[] parts;
    foreach (i, k; n.kids)
        parts ~= format(k, indent + 1, i == n.kids.length - 1 ? allow + 1 : 1);
    return "[" ~ parts.join(",\n" ~ " ".replicate(indent + 1)) ~ "]";
}

void main()
{
    int[][] exercises = [
        [],
        [1, 2, 4],
        [3, 1, 3, 1],
        [1, 2, 3, 1],
        [3, 2, 1, 3],
        [3, 3, 3, 1, 1, 3, 3, 3],
    ];
    foreach (flat; exercises)
    {
        auto flatNode = new Node(false, 0);
        foreach (v; flat) flatNode.kids ~= new Node(true, v);
        Node nest;
        toTree(flat, 0, 1, nest);
        writeln(repr(flatNode), " NESTS TO: ", repr(nest));
        writeln(" OR ", format(nest, 0, 0).replace("\n", "\n    "), "\n");
    }
}
