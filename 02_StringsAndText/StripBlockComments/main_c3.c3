// Rosetta Code: Strip block comments - https://rosettacode.org/wiki/Strip_block_comments
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

const String SAMPLE1 = `  /**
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
    }`;

const String SAMPLE2 = `  /**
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
    }`;

// Strips first nest of block comments
fn String commentstripper1(String txt, String deliml, String delimr)
{
    sz? indx = txt.index_of(deliml);
    if (catch indx) return txt;
    String rest = commentstripper1(txt[indx + deliml.len..], deliml, delimr);
    sz indx2 = rest.index_of(delimr)!!; // panics when the closing delimiter is missing
    return string::tformat("%s%s", txt[:indx], rest[indx2 + delimr.len..]);
}

// Strips nests of block comments
fn String commentstripper(String txt, String deliml = "/*", String delimr = "*/")
{
    while (try txt.index_of(deliml))
    {
        txt = commentstripper1(txt, deliml, delimr);
    }
    return txt;
}

fn void main()
{
    io::printn("\nNON-NESTED BLOCK COMMENT EXAMPLE:");
    io::printn(commentstripper(SAMPLE1));

    io::printn("\nNESTED BLOCK COMMENT EXAMPLE:");
    io::printn(commentstripper(SAMPLE2));
}
