// Rosetta Code: Strip block comments - https://rosettacode.org/wiki/Strip_block_comments
// Transliterated from main_py.py (Rosetta Code has no JavaScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function _commentstripper(txt, delim) {
  // Strips first nest of block comments
  const [deliml, delimr] = delim;
  let out = "";
  if (txt.includes(deliml)) {
    let indx = txt.indexOf(deliml);
    out += txt.slice(0, indx);
    txt = txt.slice(indx + deliml.length);
    txt = _commentstripper(txt, delim);
    if (!txt.includes(delimr)) {
      throw new Error("Cannot find closing comment delimiter in " + txt);
    }
    indx = txt.indexOf(delimr);
    out += txt.slice(indx + delimr.length);
  } else {
    out = txt;
  }
  return out;
}

function commentstripper(txt, delim = ["/*", "*/"]) {
  // Strips nests of block comments
  const [deliml] = delim;
  while (txt.includes(deliml)) {
    txt = _commentstripper(txt, delim);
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
