// Rosetta Code: Strip block comments - https://rosettacode.org/wiki/Strip_block_comments
// Transliterated from main_py.py (Rosetta Code's C# solution strips only non-nested comments, which the shared data does not allow). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;

static string CommentStripper1(string txt, string deliml, string delimr)
{
    // Strips first nest of block comments
    string output = "";
    if (txt.Contains(deliml))
    {
        int indx = txt.IndexOf(deliml, StringComparison.Ordinal);
        output += txt.Substring(0, indx);
        txt = txt.Substring(indx + deliml.Length);
        txt = CommentStripper1(txt, deliml, delimr);
        if (!txt.Contains(delimr))
        {
            throw new InvalidOperationException("Cannot find closing comment delimiter in " + txt);
        }
        indx = txt.IndexOf(delimr, StringComparison.Ordinal);
        output += txt.Substring(indx + delimr.Length);
    }
    else
    {
        output = txt;
    }
    return output;
}

static string BlockCommentStrip(string txt, string deliml = "/*", string delimr = "*/")
{
    // Strips nests of block comments
    while (txt.Contains(deliml))
    {
        txt = CommentStripper1(txt, deliml, delimr);
    }
    return txt;
}

Console.WriteLine("\nNON-NESTED BLOCK COMMENT EXAMPLE:");
string sample = string.Join("\n", new[]
{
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
});
Console.WriteLine(BlockCommentStrip(sample));

Console.WriteLine("\nNESTED BLOCK COMMENT EXAMPLE:");
sample = string.Join("\n", new[]
{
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
});
Console.WriteLine(BlockCommentStrip(sample));
