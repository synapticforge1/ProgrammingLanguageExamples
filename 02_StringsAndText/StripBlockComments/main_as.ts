// Rosetta Code: Strip block comments - https://rosettacode.org/wiki/Strip_block_comments
// Transliterated from main_py.py (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Strips first nest of block comments
function commentstripper1(txt0: string, deliml: string, delimr: string): string {
  let txt = txt0;
  let out = "";
  if (txt.includes(deliml)) {
    let indx = txt.indexOf(deliml);
    out += txt.substring(0, indx);
    txt = txt.substring(indx + deliml.length);
    txt = commentstripper1(txt, deliml, delimr);
    assert(txt.includes(delimr), "Cannot find closing comment delimiter");
    indx = txt.indexOf(delimr);
    out += txt.substring(indx + delimr.length);
  } else {
    out = txt;
  }
  return out;
}

// Strips nests of block comments
function commentstripper(txt0: string, deliml: string = "/*", delimr: string = "*/"): string {
  let txt = txt0;
  while (txt.includes(deliml)) {
    txt = commentstripper1(txt, deliml, delimr);
  }
  return txt;
}

console.log("\nNON-NESTED BLOCK COMMENT EXAMPLE:");
let sample = [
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
console.log(commentstripper(sample));

console.log("\nNESTED BLOCK COMMENT EXAMPLE:");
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
console.log(commentstripper(sample));
