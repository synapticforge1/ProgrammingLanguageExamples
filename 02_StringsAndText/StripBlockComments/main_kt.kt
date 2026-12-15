// Rosetta Code: Strip block comments - https://rosettacode.org/wiki/Strip_block_comments
// Transliterated from main_py.py (Rosetta Code's Kotlin solution uses one regex, which cannot strip nested comments). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Strips first nest of block comments
fun commentStripper1(txt0: String, deliml: String, delimr: String): String {
    var txt = txt0
    var out = ""
    if (txt.contains(deliml)) {
        var indx = txt.indexOf(deliml)
        out += txt.substring(0, indx)
        txt = txt.substring(indx + deliml.length)
        txt = commentStripper1(txt, deliml, delimr)
        require(txt.contains(delimr)) { "Cannot find closing comment delimiter in $txt" }
        indx = txt.indexOf(delimr)
        out += txt.substring(indx + delimr.length)
    } else {
        out = txt
    }
    return out
}

// Strips nests of block comments
fun stripBlockComments(txt0: String, deliml: String = "/*", delimr: String = "*/"): String {
    var txt = txt0
    while (txt.contains(deliml)) {
        txt = commentStripper1(txt, deliml, delimr)
    }
    return txt
}

fun main() {
    println("\nNON-NESTED BLOCK COMMENT EXAMPLE:")
    var sample = listOf(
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
    ).joinToString("\n")
    println(stripBlockComments(sample))

    println("\nNESTED BLOCK COMMENT EXAMPLE:")
    sample = listOf(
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
    ).joinToString("\n")
    println(stripBlockComments(sample))
}
