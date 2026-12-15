// Rosetta Code: Strip block comments - https://rosettacode.org/wiki/Strip_block_comments
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Strips first nest of block comments
let rec commentStripper1 (txt0: string) (deliml: string) (delimr: string) : string =
    if txt0.Contains(deliml) then
        let indx = txt0.IndexOf(deliml, System.StringComparison.Ordinal)
        let head = txt0.Substring(0, indx)
        let txt = commentStripper1 (txt0.Substring(indx + deliml.Length)) deliml delimr
        if not (txt.Contains(delimr)) then
            failwith ("Cannot find closing comment delimiter in " + txt)
        let indx2 = txt.IndexOf(delimr, System.StringComparison.Ordinal)
        head + txt.Substring(indx2 + delimr.Length)
    else
        txt0

// Strips nests of block comments
let commentStripper (txt0: string) (deliml: string) (delimr: string) : string =
    let mutable txt = txt0
    while txt.Contains(deliml) do
        txt <- commentStripper1 txt deliml delimr
    txt

printfn "\nNON-NESTED BLOCK COMMENT EXAMPLE:"
let sample1 =
    String.concat "\n" [
        "  /**"
        "   * Some comments"
        "   * longer comments here that we can parse."
        "   *"
        "   * Rahoo "
        "   */"
        "   function subroutine() {"
        "    a = /* inline comment */ b + c ;"
        "   }"
        "   /*/ <-- tricky comments */"
        ""
        "   /**"
        "    * Another comment."
        "    */"
        "    function something() {"
        "    }" ]
printfn "%s" (commentStripper sample1 "/*" "*/")

printfn "\nNESTED BLOCK COMMENT EXAMPLE:"
let sample2 =
    String.concat "\n" [
        "  /**"
        "   * Some comments"
        "   * longer comments here that we can parse."
        "   *"
        "   * Rahoo "
        "   *//*"
        "   function subroutine() {"
        "    a = /* inline comment */ b + c ;"
        "   }"
        "   /*/ <-- tricky comments */"
        "   */"
        "   /**"
        "    * Another comment."
        "    */"
        "    function something() {"
        "    }" ]
printfn "%s" (commentStripper sample2 "/*" "*/")
