# Rosetta Code: Strip block comments - https://rosettacode.org/wiki/Strip_block_comments
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script


def strip_nest(txt: String, deliml: String, delimr: String) raises -> String:
    # Strips the first nest of block comments (recursing into inner ones).
    var idx = txt.find(deliml)
    if idx < 0:
        return txt
    var out = String(txt[byte=0:idx])
    var rest = strip_nest(String(txt[byte = idx + deliml.byte_length() :]), deliml, delimr)
    var j = rest.find(delimr)
    if j < 0:
        raise Error("Cannot find closing comment delimiter in " + rest)
    out += String(rest[byte = j + delimr.byte_length() :])
    return out


def comment_stripper(txt: String, deliml: String, delimr: String) raises -> String:
    var t = txt
    while t.find(deliml) >= 0:
        t = strip_nest(t, deliml, delimr)
    return t


def main() raises:
    var sample1 = """  /**
   * Some comments
   * longer comments here that we can parse.
   *
   * Rahoo 
   */
   function subroutine() {
    a = /* inline comment */ b + c ;
   }
   /*/ <-- tricky comments */

   /**
    * Another comment.
    */
    function something() {
    }"""
    var sample2 = """  /**
   * Some comments
   * longer comments here that we can parse.
   *
   * Rahoo 
   *//*
   function subroutine() {
    a = /* inline comment */ b + c ;
   }
   /*/ <-- tricky comments */
   */
   /**
    * Another comment.
    */
    function something() {
    }"""
    print("\nNON-NESTED BLOCK COMMENT EXAMPLE:")
    print(comment_stripper(sample1, "/*", "*/"))
    print("\nNESTED BLOCK COMMENT EXAMPLE:")
    print(comment_stripper(sample2, "/*", "*/"))
