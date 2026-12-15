// Rosetta Code: Strip control codes and extended characters from a string - https://rosettacode.org/wiki/Strip_control_codes_and_extended_characters_from_a_string
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data (one string, both results; the loop decodes code points, so stripChars is no longer nothrow). See ATTRIBUTION.md.
import std.traits;

S stripChars(S)(S s, bool function(dchar) pure nothrow mustStrip)
        pure if (isSomeString!S) {
    S result;
    foreach (dchar c; s) { // decode code points (a plain foreach would split the UTF-8 bytes)
        if (!mustStrip(c))
            result ~= c;
    }
    return result;
}

void main() {
    import std.stdio, std.uni;
    auto s = "\u0008a\u0000b\n\rc\fdÃ";
    writeln(s.stripChars( c => isControl(c) || c == '\u007F' ));
    writeln(s.stripChars( c => isControl(c) || c >= '\u007F' ));
}
