# Rosetta Code: Strip block comments - https://rosettacode.org/wiki/Strip_block_comments
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Strips first nest of block comments
def commentstripper1 [txt: string, deliml: string, delimr: string] {
    if ($txt | str contains $deliml) {
        let indx = ($txt | str index-of $deliml)
        let head = ($txt | str substring 0..<$indx)
        let rest = (commentstripper1 ($txt | str substring ($indx + ($deliml | str length))..) $deliml $delimr)
        if not ($rest | str contains $delimr) {
            error make {msg: $"Cannot find closing comment delimiter in ($rest)"}
        }
        let indx2 = ($rest | str index-of $delimr)
        $head + ($rest | str substring ($indx2 + ($delimr | str length))..)
    } else {
        $txt
    }
}

# Strips nests of block comments
def commentstripper [txt: string, deliml: string = "/*", delimr: string = "*/"] {
    mut t = $txt
    while ($t | str contains $deliml) {
        $t = (commentstripper1 $t $deliml $delimr)
    }
    $t
}

print "\nNON-NESTED BLOCK COMMENT EXAMPLE:"
let sample1 = [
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
    "    }"
] | str join "\n"
print (commentstripper $sample1)

print "\nNESTED BLOCK COMMENT EXAMPLE:"
let sample2 = [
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
    "    }"
] | str join "\n"
print (commentstripper $sample2)
