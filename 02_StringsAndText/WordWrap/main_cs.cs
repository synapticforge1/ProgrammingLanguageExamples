// Rosetta Code: Word wrap - https://rosettacode.org/wiki/Word_wrap
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data (words are split on single spaces, so the double space after a period is kept, as in Python's textwrap). See ATTRIBUTION.md.
using System;
using System.Collections.Generic;

const string Txt = "Reformat the single paragraph in 'text' to fit in lines of no more than 'width' columns, "
    + "and return a new string containing the entire wrapped paragraph.  As with wrap(), tabs are "
    + "expanded and other whitespace characters converted to space.  See TextWrapper class for "
    + "available keyword args to customize wrapping behaviour.";

foreach (var lineWidth in new[] { 75, 45, 85 })
{
    if (lineWidth != 75) Console.WriteLine();
    Console.WriteLine(Wrap(Txt, lineWidth));
}

static string Wrap(string text, int lineWidth)
{
    return string.Join(string.Empty, WrapWords(text.Split(' '), lineWidth));
}

static IEnumerable<string> WrapWords(IEnumerable<string> words, int lineWidth)
{
    var currentWidth = 0;
    var first = true;
    foreach (var word in words)
    {
        if (!first)
        {
            if (currentWidth + word.Length < lineWidth)
            {
                currentWidth++;
                yield return " ";
            }
            else
            {
                currentWidth = 0;
                yield return "\n";
            }
        }
        first = false;
        currentWidth += word.Length;
        yield return word;
    }
}
