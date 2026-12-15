// Rosetta Code: Strip block comments - https://rosettacode.org/wiki/Strip_block_comments
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Strips first nest of block comments
string commentstripper1 (string txt0, string deliml, string delimr) {
    string txt = txt0;
    string output = "";
    if (txt.contains (deliml)) {
        int indx = txt.index_of (deliml);
        output += txt.substring (0, indx);
        txt = txt.substring (indx + deliml.length);
        txt = commentstripper1 (txt, deliml, delimr);
        assert (txt.contains (delimr));
        indx = txt.index_of (delimr);
        output += txt.substring (indx + delimr.length);
    } else {
        output = txt;
    }
    return output;
}

// Strips nests of block comments
string commentstripper (string txt0, string deliml = "/*", string delimr = "*/") {
    string txt = txt0;
    while (txt.contains (deliml)) {
        txt = commentstripper1 (txt, deliml, delimr);
    }
    return txt;
}

void main () {
    print ("\nNON-NESTED BLOCK COMMENT EXAMPLE:\n");
    string[] lines1 = {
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
        "    }"
    };
    print ("%s\n", commentstripper (string.joinv ("\n", lines1)));

    print ("\nNESTED BLOCK COMMENT EXAMPLE:\n");
    string[] lines2 = {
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
        "    }"
    };
    print ("%s\n", commentstripper (string.joinv ("\n", lines2)));
}
