// Rosetta Code: Wordle comparison - https://rosettacode.org/wiki/Wordle_comparison
// Transliterated from main_cpp.cpp (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio;
import std.conv : to;
import std.array : join;
import std.algorithm : map;

// 2 = right letter and place, 1 = elsewhere in the answer, 0 = not in the answer
int[] wordle(dstring answer, dstring guess)
{
    auto answerCopy = answer.dup;
    auto result = new int[guess.length]; // all zero by default
    foreach (i; 0 .. guess.length)
    {
        if (guess[i] == answerCopy[i])
        {
            answerCopy[i] = 0;
            result[i] = 2;
        }
    }
    foreach (i; 0 .. guess.length)
    {
        if (result[i] == 2)
            continue;
        foreach (j; 0 .. guess.length)
        {
            if (answerCopy[j] == guess[i])
            {
                answerCopy[j] = 0;
                result[i] = 1;
                break;
            }
        }
    }
    return result;
}

void main()
{
    immutable names = ["gray", "amber", "green"];
    immutable string[2][] pairs = [
        ["ALLOW", "LOLLY"],
        ["CHANT", "LATTE"],
        ["ROBIN", "ALERT"],
        ["ROBIN", "SONIC"],
        ["ROBIN", "ROBIN"],
        ["BULLY", "LOLLY"],
        ["ADAPT", "SÅLÅD"],
        ["Ukraine", "Ukraíne"],
        ["BBAAB", "BBBBBAA"],
        ["BBAABBB", "AABBBAA"],
    ];
    write("Target -> Guess -> Scores\n\n");
    foreach (pair; pairs)
    {
        auto a = pair[0].to!dstring;
        auto g = pair[1].to!dstring;
        if (a.length != 5)
            writefln("%s: Expected 5 character target.", pair[0]);
        else if (g.length != 5)
            writefln("%s: Expected 5 character guess.", pair[1]);
        else
        {
            auto res = wordle(a, g);
            writefln("%s -> %s -> [%s] -> %s", pair[0], pair[1],
                res.map!(r => r.to!string).join(", "),
                res.map!(r => names[r]).join(" "));
        }
    }
}
