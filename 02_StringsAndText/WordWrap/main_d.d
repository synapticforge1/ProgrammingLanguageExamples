// Rosetta Code: Word wrap - https://rosettacode.org/wiki/Word_wrap
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data (words are split on single spaces, so the double space after a period is kept, as in Python's textwrap). See ATTRIBUTION.md.
import std.stdio;
import std.array : split;

string wrap(in string text, in int lineWidth) {
    auto words = text.split(' ');
    string wrapped = words[0];
    int spaceLeft = lineWidth - cast(int)wrapped.length;
    foreach (word; words[1 .. $])
        if (word.length + 1 > spaceLeft) {
            wrapped ~= "\n" ~ word;
            spaceLeft = lineWidth - cast(int)word.length;
        } else {
            wrapped ~= " " ~ word;
            spaceLeft -= 1 + word.length;
        }
    return wrapped;
}

void main() {
    immutable txt = "Reformat the single paragraph in 'text' to fit in lines of no more than 'width' columns, and return a new string containing the entire wrapped paragraph.  As with wrap(), tabs are expanded and other whitespace characters converted to space.  See TextWrapper class for available keyword args to customize wrapping behaviour.";
    writeln(wrap(txt, 75));
    writeln();
    writeln(wrap(txt, 45));
    writeln();
    writeln(wrap(txt, 85));
}
