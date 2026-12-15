// Rosetta Code: Strip block comments - https://rosettacode.org/wiki/Strip_block_comments
// Transliterated from main_py.py (Rosetta Code's D solution splits comments from code with regexes and treats them as non-nested). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio;
import std.string : indexOf;
import std.array : join;

// Strips first nest of block comments
string commentStripper1(string txt, string deliml, string delimr) {
    string output;
    if (txt.indexOf(deliml) >= 0) {
        auto indx = txt.indexOf(deliml);
        output ~= txt[0 .. indx];
        txt = txt[indx + deliml.length .. $];
        txt = commentStripper1(txt, deliml, delimr);
        assert(txt.indexOf(delimr) >= 0, "Cannot find closing comment delimiter in " ~ txt);
        indx = txt.indexOf(delimr);
        output ~= txt[indx + delimr.length .. $];
    } else {
        output = txt;
    }
    return output;
}

// Strips nests of block comments
string commentStripper(string txt, string deliml = "/*", string delimr = "*/") {
    while (txt.indexOf(deliml) >= 0) {
        txt = commentStripper1(txt, deliml, delimr);
    }
    return txt;
}

void main() {
    writeln("\nNON-NESTED BLOCK COMMENT EXAMPLE:");
    string sample = [
        "  /**",
        "   * Some comments",
        "   * longer comments here that we can parse.",
        "   *",
        "   * Rahoo ",
        "   */",
        "   function subroutine() {",
        "    a = /* inline comment */ b + c ;",
        "   }",
        "   /*/ <-- tricky comments */",
        "",
        "   /**",
        "    * Another comment.",
        "    */",
        "    function something() {",
        "    }",
    ].join("\n");
    writeln(commentStripper(sample));

    writeln("\nNESTED BLOCK COMMENT EXAMPLE:");
    sample = [
        "  /**",
        "   * Some comments",
        "   * longer comments here that we can parse.",
        "   *",
        "   * Rahoo ",
        "   *//*",
        "   function subroutine() {",
        "    a = /* inline comment */ b + c ;",
        "   }",
        "   /*/ <-- tricky comments */",
        "   */",
        "   /**",
        "    * Another comment.",
        "    */",
        "    function something() {",
        "    }",
    ].join("\n");
    writeln(commentStripper(sample));
}
