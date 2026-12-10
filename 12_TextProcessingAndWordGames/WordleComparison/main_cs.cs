// Rosetta Code: Wordle comparison - https://rosettacode.org/wiki/Wordle_comparison
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;

Console.OutputEncoding = new UTF8Encoding(false);
var pairs = new (string, string)[]
{
    ("ALLOW", "LOLLY"), ("CHANT", "LATTE"), ("ROBIN", "ALERT"),
    ("ROBIN", "SONIC"), ("ROBIN", "ROBIN"), ("BULLY", "LOLLY"),
    ("ADAPT", "SÅLÅD"), ("Ukraine", "Ukraíne"), ("BBAAB", "BBBBBAA"),
    ("BBAABBB", "AABBBAA")
};
Console.Write("Target -> Guess -> Scores\n\n");
foreach (var (target, guess) in pairs)
    Console.Write(WordleReport(target, guess) + "\n");

// 2 = right letter and place, 1 = elsewhere in the answer, 0 = not in the answer
static List<int> Wordle(string answer, string guess)
{
    if (answer.Length != guess.Length)
    {
        throw new ArgumentException("The two words must be of the same length.");
    }
    var result = Enumerable.Repeat(0, guess.Length).ToList();
    var answerCopy = answer.ToCharArray();
    for (int i = 0; i < guess.Length; i++)
    {
        if (answer[i] == guess[i])
        {
            answerCopy[i] = '\0';
            result[i] = 2;
        }
    }
    for (int i = 0; i < guess.Length; i++)
    {
        if (result[i] == 2) continue;
        int index = Array.IndexOf(answerCopy, guess[i]);
        if (index >= 0)
        {
            answerCopy[index] = '\0';
            result[i] = 1;
        }
    }
    return result;
}

static string WordleReport(string target, string guess)
{
    string[] names = { "gray", "amber", "green" };
    if (target.Length != 5) return $"{target}: Expected 5 character target.";
    if (guess.Length != 5) return $"{guess}: Expected 5 character guess.";
    var scores = Wordle(target, guess);
    return $"{target} -> {guess} -> [{string.Join(", ", scores)}] -> {string.Join(" ", scores.Select(s => names[s]))}";
}
