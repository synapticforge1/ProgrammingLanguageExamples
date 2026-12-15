// Rosetta Code: Strip comments from a string - https://rosettacode.org/wiki/Strip_comments_from_a_string
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data (strip added for the task's trimming rule). See ATTRIBUTION.md.
import std.stdio, std.regex, std.string : strip;

string remove1LineComment(in string s, in string pat=";#") {
    const re = "([^" ~ pat ~ "]*)([" ~ pat ~ `])[^\n\r]*([\n\r]|$)`;
    return s.replace(regex(re, "gm"), "$1$3").strip();
}

void main() {
    const s = "apples ; pears # and bananas";

    writeln(s.remove1LineComment(";#"));
    writeln(s.remove1LineComment("!"));
}
