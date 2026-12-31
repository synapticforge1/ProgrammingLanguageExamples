// Rosetta Code: Ukkonen’s suffix tree construction - https://rosettacode.org/wiki/Ukkonen%E2%80%99s_suffix_tree_construction
// Transliterated from main_go.go (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Diagnostics;
using System.IO;
using System.Text;

Console.WriteLine("Longest Repeated Substring in:\n");
string[] tests =
{
    "GEEKSFORGEEKS$", "AAAAAAAAAA$", "ABCDEFG$", "ABABABA$",
    "ATCGATCGA$", "banana$", "abcpqrabpqpq$", "pqrpqpqabab$",
};
foreach (var t in tests)
{
    SuffixTree.Build(t, 128);
    SuffixTree.GetLongestRepeatedSubstring("");
}
Console.WriteLine();

var piStr = File.ReadAllText("rsc/piDigits.txt").Trim();
foreach (var number in new[] { 1000, 10000, 100000 })
{
    var sw = Stopwatch.StartNew();
    SuffixTree.Build(piStr.Substring(0, number) + "$", 58);
    SuffixTree.GetLongestRepeatedSubstring($"first {number} d.p. of Pi");
    Console.Error.WriteLine($"  (this took {sw.ElapsedMilliseconds}ms)");
}
Console.WriteLine("\nTimings are written to stderr.");

static class SuffixTree
{
    const int Leaf = -2; // an end of Leaf means "the current leafEnd"

    static int maxChar = 128;
    static string text = "";
    static int size;

    // node arrays; node 0 is the root, so a child slot of 0 means "no child"
    static int[] startA = new int[0], endA = new int[0], linkA = new int[0], sidxA = new int[0], child = new int[0];
    static int nodeCount;

    static int root, lastNewNode = -1, activeNode, activeEdge = -1, activeLength, remainingSuffixCount, leafEnd = -1;

    static int NewNode(int start, int end)
    {
        int n = nodeCount++;
        startA[n] = start;
        endA[n] = end;
        linkA[n] = root;
        sidxA[n] = -1;
        return n;
    }

    static int EdgeLength(int n)
    {
        if (n == root) return 0;
        return (endA[n] == Leaf ? leafEnd : endA[n]) - startA[n] + 1;
    }

    static bool WalkDown(int curr)
    {
        int len = EdgeLength(curr);
        if (activeLength >= len)
        {
            activeEdge += len;
            activeLength -= len;
            activeNode = curr;
            return true;
        }
        return false;
    }

    static void ExtendSuffixTree(int pos)
    {
        int c = text[pos];
        leafEnd = pos;
        remainingSuffixCount++;
        lastNewNode = -1;
        while (remainingSuffixCount > 0)
        {
            if (activeLength == 0) activeEdge = pos;
            int idx = activeNode * maxChar + text[activeEdge];
            if (child[idx] == 0)
            {
                child[idx] = NewNode(pos, Leaf);
                if (lastNewNode != -1)
                {
                    linkA[lastNewNode] = activeNode;
                    lastNewNode = -1;
                }
            }
            else
            {
                int next = child[idx];
                if (WalkDown(next)) continue;
                if (text[startA[next] + activeLength] == c)
                {
                    if (lastNewNode != -1 && activeNode != root)
                    {
                        linkA[lastNewNode] = activeNode;
                        lastNewNode = -1;
                    }
                    activeLength++;
                    break;
                }
                int split = NewNode(startA[next], startA[next] + activeLength - 1);
                child[activeNode * maxChar + text[activeEdge]] = split;
                child[split * maxChar + c] = NewNode(pos, Leaf);
                startA[next] += activeLength;
                child[split * maxChar + text[startA[next]]] = next;
                if (lastNewNode != -1) linkA[lastNewNode] = split;
                lastNewNode = split;
            }
            remainingSuffixCount--;
            if (activeNode == root && activeLength > 0)
            {
                activeLength--;
                activeEdge = pos - remainingSuffixCount + 1;
            }
            else if (activeNode != root)
            {
                activeNode = linkA[activeNode];
            }
        }
    }

    static void SetSuffixIndexByDFS(int n, int labelHeight)
    {
        bool leaf = true;
        for (int i = 0; i < maxChar; i++)
        {
            int c = child[n * maxChar + i];
            if (c != 0)
            {
                leaf = false;
                SetSuffixIndexByDFS(c, labelHeight + EdgeLength(c));
            }
        }
        if (leaf) sidxA[n] = size - labelHeight;
    }

    public static void Build(string s, int alphabet)
    {
        text = s;
        maxChar = alphabet;
        size = s.Length;
        int maxNodes = 2 * size + 2;
        startA = new int[maxNodes];
        endA = new int[maxNodes];
        linkA = new int[maxNodes];
        sidxA = new int[maxNodes];
        child = new int[maxNodes * maxChar];
        nodeCount = 0;
        root = 0;
        root = NewNode(-1, -1);
        activeNode = root;
        activeEdge = -1;
        activeLength = 0;
        remainingSuffixCount = 0;
        leafEnd = -1;
        for (int i = 0; i < size; i++) ExtendSuffixTree(i);
        SetSuffixIndexByDFS(root, 0);
    }

    static int maxHeight, substringStartIndex;

    static void DoTraversal(int n, int labelHeight)
    {
        if (sidxA[n] == -1)
        {
            for (int i = 0; i < maxChar; i++)
            {
                int c = child[n * maxChar + i];
                if (c != 0) DoTraversal(c, labelHeight + EdgeLength(c));
            }
        }
        else if (sidxA[n] > -1 && maxHeight < labelHeight - EdgeLength(n))
        {
            maxHeight = labelHeight - EdgeLength(n);
            substringStartIndex = sidxA[n];
        }
    }

    public static void GetLongestRepeatedSubstring(string label)
    {
        maxHeight = 0;
        substringStartIndex = 0;
        DoTraversal(root, 0);
        var b = new StringBuilder($"  {(label.Length == 0 ? text : label)} is: ");
        if (maxHeight == 0) b.Append("No repeated substring");
        else b.Append(text, substringStartIndex, maxHeight);
        Console.WriteLine(b.ToString());
    }
}
