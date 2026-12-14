// Rosetta Code: Tree datastructures - https://rosettacode.org/wiki/Tree_datastructures
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;

Console.OutputEncoding = new UTF8Encoding(false);

Console.WriteLine("Start Nest format:");
var nest = new Node("RosettaCode",
    new Node("rocks", new Node("code"), new Node("comparison"), new Node("wiki")),
    new Node("mocks", new Node("trolling")));
Console.WriteLine(Pp(nest, 0, 0));

Console.WriteLine("\n... To Indent format:");
var asInd = new List<(int Depth, string Name)>();
ToIndent(nest, 0, asInd);
Console.WriteLine(PpIndent(asInd));

Console.WriteLine("\n... To Nest format:");
var root = new Node(asInd[0].Name);
int pos = 1;
ToNest(asInd, ref pos, 1, root);
Console.WriteLine(Pp(root, 0, 0));

if (!nest.Same(root)) Console.WriteLine("Whoops round-trip issues");

// Python repr of a nest node: ('name', [child, ...])
static string Repr(Node n) => $"('{n.Name}', {ReprList(n.Children)})";
static string ReprList(List<Node> kids) => "[" + string.Join(", ", kids.Select(Repr)) + "]";

// pprint with width 25: break what does not fit
static string Pp(Node n, int indent, int allow)
{
    var r = Repr(n);
    if (r.Length <= 25 - indent - allow) return r;
    return $"('{n.Name}',\n" + new string(' ', indent + 1) + PpList(n.Children, indent + 1, allow + 1) + ")";
}

static string PpList(List<Node> kids, int indent, int allow)
{
    var r = ReprList(kids);
    if (r.Length <= 25 - indent - allow) return r;
    var parts = kids.Select((k, i) => Pp(k, indent + 1, i == kids.Count - 1 ? allow + 1 : 1));
    return "[" + string.Join(",\n" + new string(' ', indent + 1), parts) + "]";
}

static string PpIndent(List<(int Depth, string Name)> flat)
{
    var items = flat.Select(it => $"({it.Depth}, '{it.Name}')").ToList();
    var one = "[" + string.Join(", ", items) + "]";
    return one.Length <= 25 ? one : "[" + string.Join(",\n ", items) + "]";
}

static void ToIndent(Node node, int depth, List<(int Depth, string Name)> flat)
{
    flat.Add((depth, node.Name));
    foreach (var child in node.Children) ToIndent(child, depth + 1, flat);
}

// Consumes the items at this depth from pos on, adding them (and their descendants) to parent.
static void ToNest(List<(int Depth, string Name)> flat, ref int pos, int depth, Node parent)
{
    while (pos < flat.Count && flat[pos].Depth == depth)
    {
        var child = new Node(flat[pos].Name);
        pos++;
        parent.Children.Add(child);
        ToNest(flat, ref pos, depth + 1, child);
    }
}

// nest form: a name and a (possibly empty) list of child nodes
class Node
{
    public string Name;
    public List<Node> Children;

    public Node(string name, params Node[] kids)
    {
        Name = name;
        Children = new List<Node>(kids);
    }

    public bool Same(Node o) =>
        Name == o.Name && Children.Count == o.Children.Count && Children.Zip(o.Children).All(p => p.First.Same(p.Second));
}
