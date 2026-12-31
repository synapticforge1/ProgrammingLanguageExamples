// Rosetta Code: Ukkonen’s suffix tree construction - https://rosettacode.org/wiki/Ukkonen%E2%80%99s_suffix_tree_construction
// Transliterated from main_go.go (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio;
import std.file : readText;
import std.string : strip;
import std.format : format;
import core.time : MonoTime;

enum LEAF = -2; // an end of LEAF means "the current leafEnd"

int maxChar = 128;
string text;
int size;

// node arrays; node 0 is the root, so a child slot of 0 means "no child"
int[] startA, endA, linkA, sidxA, child;
int nodeCount;

int root, lastNewNode, activeNode, activeEdge, activeLength, remainingSuffixCount, leafEnd;
int maxHeight, substringStartIndex;

int newNode(int start, int end)
{
    int n = nodeCount++;
    startA[n] = start;
    endA[n] = end;
    linkA[n] = root;
    sidxA[n] = -1;
    return n;
}

int edgeLength(int n)
{
    if (n == root) return 0;
    return (endA[n] == LEAF ? leafEnd : endA[n]) - startA[n] + 1;
}

bool walkDown(int curr)
{
    int len = edgeLength(curr);
    if (activeLength >= len)
    {
        activeEdge += len;
        activeLength -= len;
        activeNode = curr;
        return true;
    }
    return false;
}

void extendSuffixTree(int pos)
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
            child[idx] = newNode(pos, LEAF);
            if (lastNewNode != -1)
            {
                linkA[lastNewNode] = activeNode;
                lastNewNode = -1;
            }
        }
        else
        {
            int next = child[idx];
            if (walkDown(next)) continue;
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
            int split = newNode(startA[next], startA[next] + activeLength - 1);
            child[activeNode * maxChar + text[activeEdge]] = split;
            child[split * maxChar + c] = newNode(pos, LEAF);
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

void setSuffixIndexByDFS(int n, int labelHeight)
{
    bool isLeaf = true;
    foreach (i; 0 .. maxChar)
    {
        int c = child[n * maxChar + i];
        if (c != 0)
        {
            isLeaf = false;
            setSuffixIndexByDFS(c, labelHeight + edgeLength(c));
        }
    }
    if (isLeaf) sidxA[n] = size - labelHeight;
}

void buildSuffixTree(string s, int alphabet)
{
    text = s;
    maxChar = alphabet;
    size = cast(int) s.length;
    int maxNodes = 2 * size + 2;
    startA = new int[maxNodes];
    endA = new int[maxNodes];
    linkA = new int[maxNodes];
    sidxA = new int[maxNodes];
    child = new int[maxNodes * maxChar];
    nodeCount = 0;
    root = 0;
    root = newNode(-1, -1);
    activeNode = root;
    activeEdge = -1;
    activeLength = 0;
    remainingSuffixCount = 0;
    leafEnd = -1;
    foreach (i; 0 .. size) extendSuffixTree(i);
    setSuffixIndexByDFS(root, 0);
}

void doTraversal(int n, int labelHeight)
{
    if (sidxA[n] == -1)
    {
        foreach (i; 0 .. maxChar)
        {
            int c = child[n * maxChar + i];
            if (c != 0) doTraversal(c, labelHeight + edgeLength(c));
        }
    }
    else if (sidxA[n] > -1 && maxHeight < labelHeight - edgeLength(n))
    {
        maxHeight = labelHeight - edgeLength(n);
        substringStartIndex = sidxA[n];
    }
}

void getLongestRepeatedSubstring(string label)
{
    maxHeight = 0;
    substringStartIndex = 0;
    doTraversal(root, 0);
    string shown = label.length == 0 ? text : label;
    if (maxHeight == 0)
        writefln("  %s is: No repeated substring", shown);
    else
        writefln("  %s is: %s", shown, text[substringStartIndex .. substringStartIndex + maxHeight]);
}

void main()
{
    string[] tests = ["GEEKSFORGEEKS$", "AAAAAAAAAA$", "ABCDEFG$", "ABABABA$",
                      "ATCGATCGA$", "banana$", "abcpqrabpqpq$", "pqrpqpqabab$"];
    writeln("Longest Repeated Substring in:\n");
    foreach (t; tests)
    {
        buildSuffixTree(t, 128);
        getLongestRepeatedSubstring("");
    }
    writeln();

    string piStr = readText("rsc/piDigits.txt").strip();
    foreach (number; [1000, 10000, 100000])
    {
        auto start = MonoTime.currTime;
        buildSuffixTree(piStr[0 .. number] ~ "$", 58);
        getLongestRepeatedSubstring(format("first %d d.p. of Pi", number));
        stderr.writefln("  (this took %dms)", (MonoTime.currTime - start).total!"msecs");
    }
    writeln("\nTimings are written to stderr.");
}
