// Rosetta Code: Word wrap - https://rosettacode.org/wiki/Word_wrap
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data (the search for the last space looks at limit + 1 characters so a line may be exactly limit wide, as in Python's textwrap). See ATTRIBUTION.md.
function wrap(text, limit) {
  if (text.length > limit) {
    // find the last space within limit
    var edge = text.slice(0, limit + 1).lastIndexOf(' ');
    if (edge > 0) {
      var line = text.slice(0, edge);
      var remainder = text.slice(edge + 1);
      return line + '\n' + wrap(remainder, limit);
    }
  }
  return text;
}

const txt = "Reformat the single paragraph in 'text' to fit in lines of no more than 'width' columns, " +
  "and return a new string containing the entire wrapped paragraph.  As with wrap(), tabs are " +
  "expanded and other whitespace characters converted to space.  See TextWrapper class for " +
  "available keyword args to customize wrapping behaviour.";

console.log(wrap(txt, 75));
console.log("");
console.log(wrap(txt, 45));
console.log("");
console.log(wrap(txt, 85));
