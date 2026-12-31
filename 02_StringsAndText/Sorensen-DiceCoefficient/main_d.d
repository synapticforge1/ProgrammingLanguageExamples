// Rosetta Code: Sørensen–Dice coefficient - https://rosettacode.org/wiki/Sorensen%E2%80%93Dice_coefficient
// Transliterated from main_py.py (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.algorithm : min, sort;
import std.array : array, split;
import std.file : readText;
import std.stdio : writefln, writeln;
import std.string : toLower;
import std.utf : byDchar;
import std.conv : to;

// convert a phrase into a count of bigram tokens of its words
int[string] tokenizetext(string txt, out int total)
{
    int[string] tokens;
    total = 0;
    foreach (wrd; txt.toLower().split(' '))
    {
        dchar[] r = wrd.byDchar.array;
        if (r.length == 1)
        {
            tokens[wrd]++;
            total++;
        }
        else
        {
            for (size_t i = 0; i + 1 < r.length; i++)
            {
                tokens[r[i .. i + 2].to!string]++;
                total++;
            }
        }
    }
    return tokens;
}

// Sorenson-Dice similarity of multisets
double sorensonDice(string text1, string text2)
{
    int n1, n2;
    auto bc1 = tokenizetext(text1, n1);
    auto bc2 = tokenizetext(text2, n2);
    int inter = 0;
    foreach (k, n; bc1)
        if (auto p = k in bc2)
            inter += min(n, *p);
    return 2.0 * inter / (n1 + n2);
}

struct TaskValue
{
    double val;
    string task;
}

void main()
{
    string[] alltasks = readText("rsc/tasklist_sorenson.txt").split('\n');
    foreach (testtext; ["Primordial primes", "Sunkist-Giuliani formula", "Sieve of Euripides", "Chowder numbers"])
    {
        TaskValue[] taskvalues;
        foreach (t; alltasks)
            taskvalues ~= TaskValue(sorensonDice(testtext, t), t);
        // value descending, ties by task text descending
        taskvalues.sort!((a, b) => a.val != b.val ? a.val > b.val : a.task > b.task);
        writeln("\n", testtext, ":");
        foreach (tv; taskvalues[0 .. 5])
            writefln("  %.6f  %s", tv.val, tv.task);
    }
}
