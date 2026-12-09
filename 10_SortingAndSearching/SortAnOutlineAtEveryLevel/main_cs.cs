// Rosetta Code: Sort an outline at every level - https://rosettacode.org/wiki/Sort_an_outline_at_every_level
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
var spaces = new Outline("\nzeta\n    beta\n    gamma\n        lambda\n        kappa\n        mu\n    delta\nalpha\n    theta\n    iota\n    epsilon");
var tabs = new Outline("\nzeta\n\tgamma\n\t\tmu\n\t\tlambda\n\t\tkappa\n\tdelta\n\tbeta\nalpha\n\ttheta\n\tiota\n\tepsilon");
Console.WriteLine($"Given the text containing spaces: {spaces.Str(0)}");
Console.WriteLine($"The ascending sorted text is: {spaces.Str(1)}");
Console.WriteLine($"The descending sorted text is: {spaces.Str(2)}");
Console.WriteLine($"Given the text containing tabs: {tabs.Str(0)}");
Console.WriteLine($"The ascending sorted text is: {tabs.Str(1)}");
Console.WriteLine($"The descending sorted text is: {tabs.Str(2)}");

Console.WriteLine("Trying to parse the first bad outline:");
try { new Outline("\nalpha\n    epsilon\n\tiota\n    theta\nzeta\n    beta\n    delta\n    gamma\n    \tkappa\n        lambda\n        mu"); }
catch (ArgumentException e) { Console.WriteLine($"Error: {e.Message}"); }
Console.WriteLine("Trying to parse the second bad outline:");
try { new Outline("\nzeta\n    beta\n   gamma\n        lambda\n         kappa\n        mu\n    delta\nalpha\n    theta\n    iota\n    epsilon"); }
catch (ArgumentException e) { Console.WriteLine($"Error: {e.Message}"); }

record Node(string Text, int Level, int Parent);

class Outline
{
    readonly List<Node> nodes = new();
    readonly string indent = "    ";

    // like the Python split_line: all-blank lines give (line, " ")
    static (string, string) SplitLine(string line)
    {
        for (int i = 0; i < line.Length; i++)
            if (line[i] != ' ' && line[i] != '\t') return (line[..i], line[i..]);
        return (line, " ");
    }

    public Outline(string text)
    {
        var lines = text.Split('\n');
        foreach (var l in lines)
        {
            var blank = SplitLine(l).Item1;
            if (blank.Length > 0) { indent = blank; break; }
        }
        if (indent.Contains(' ') && indent.Contains('\t'))
            throw new ArgumentException("Mixed tabs and spaces are not allowed");
        nodes.Add(new Node("", 0, -1));
        int parent = 0, prev = 0;
        for (int i = 0; i < lines.Length; i++)
        {
            var (blank, content) = SplitLine(lines[i]);
            int cur = blank.Length / indent.Length;
            if (cur * indent.Length != blank.Length) throw new ArgumentException($"Invalid indentation on line {i}");
            if (cur > prev) parent = i;
            else if (cur < prev) parent = nodes.FindLastIndex(n => n.Level == cur);
            prev = cur;
            nodes.Add(new Node(content, cur + 1, parent));
        }
    }

    // mode: 0 as given, 1 ascending, 2 descending
    void Render(int n, int mode, System.Text.StringBuilder sb)
    {
        for (int i = 0; i < nodes[n].Level; i++) sb.Append(indent);
        sb.Append(nodes[n].Text).Append('\n');
        var kids = Enumerable.Range(0, nodes.Count).Where(i => nodes[i].Parent == n).ToList();
        if (mode == 1) kids = kids.OrderBy(i => nodes[i].Text, StringComparer.Ordinal).ToList();
        if (mode == 2) kids = kids.OrderByDescending(i => nodes[i].Text, StringComparer.Ordinal).ToList();
        foreach (var k in kids) Render(k, mode, sb);
    }

    public string Str(int mode)
    {
        var sb = new System.Text.StringBuilder();
        Render(0, mode, sb);
        return sb.ToString();
    }
}
