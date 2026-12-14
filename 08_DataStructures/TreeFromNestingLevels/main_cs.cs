// Rosetta Code: Tree from nesting levels - https://rosettacode.org/wiki/Tree_from_nesting_levels
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Python's pprint (width 9) is reproduced by Tree.Format().
public static class TreeFromNestingLevels
{
    public static void Main()
    {
        List<int[]> tests = [[], [1,2,4], [3,1,3,1], [1,2,3,1], [3,2,1,3], [3,3,3,1,1,3,3,3]];
        foreach (var test in tests) {
            var tree = BuildTree(test);
            string input = $"[{string.Join(", ", test)}]";
            Console.Write($"{input} NESTS TO: {tree}\n");
            Console.Write($" OR {tree.Format(0, 0).Replace("\n", "\n    ")}\n\n");
        }
    }

    private static Tree BuildTree(int[] levels)
    {
        Tree root = new(0);
        Tree current = root;
        foreach (int level in levels) {
            while (current.Level > level) current = current.Parent;
            current = current.Parent.Add(level);
        }
        return root;
    }

    private class Tree
    {
        public int Level { get; }
        public Tree Parent { get; }
        private readonly List<Tree> children = [];

        public Tree(int level, Tree? parent = null)
        {
            Level = level;
            Parent = parent ?? this;
        }

        public Tree Add(int level)
        {
            if (Level == level) return this;
            Tree tree = new(Level + 1, this);
            children.Add(tree);
            return tree.Add(level);
        }

        public override string ToString() => children.Count == 0
            ? (Level == 0 ? "[]" : $"{Level}")
            : $"[{string.Join(", ", children.Select(c => c.ToString()))}]";

        // pprint's _format with width 9
        public string Format(int indent, int allow)
        {
            string r = ToString();
            if (children.Count == 0 || r.Length <= 9 - indent - allow) return r;
            var parts = children.Select((c, i) => c.Format(indent + 1, i == children.Count - 1 ? allow + 1 : 1));
            return "[" + string.Join(",\n" + new string(' ', indent + 1), parts) + "]";
        }

    }

}
