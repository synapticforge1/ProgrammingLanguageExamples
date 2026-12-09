// Rosetta Code: Visualize a tree - https://rosettacode.org/wiki/Visualize_a_tree
// Adapted from the Rosetta Code C# solution (GFDL 1.3): its Tree class and recursive Print now give the shared pprint layout of the shared test data. See ATTRIBUTION.md.
using System;
using System.Linq;

Tree[] trees = {
    T(1, 2, 3, 4, 5, 6, 7, 8),
    T(1, T(T(2, 3), T(4, T(5, T(T(6, 7), 8))))),
    T(T(T(T(1, 2), 3), 4), 5, 6, 7, 8),
};
foreach (var tree in trees) {
    Console.WriteLine("\nTree " + tree + " can be pprint'd as:");
    tree.Print(0);
    Console.WriteLine();
}

static Tree T(params Tree[] children) => new Tree(0, children);

class Tree
{
    public Tree(int value, params Tree[] children) => (Value, Children) = (value, children);
    public static implicit operator Tree(int value) => new Tree(value);
    public int Value { get; }
    public Tree[] Children { get; }

    public override string ToString() =>
        Children.Length == 0 ? Value.ToString() : "(" + string.Join(", ", Children.Select(c => c.ToString())) + ")";

    public void Print(int indent)
    {
        if (Children.Length == 0) {
            Console.Write(Value);
            return;
        }
        Console.Write("(");
        for (int c = 0; c < Children.Length; c++) {
            if (c > 0) Console.Write(",\n" + new string(' ', indent + 1));
            Children[c].Print(indent + 1);
        }
        Console.Write(")");
    }
}
