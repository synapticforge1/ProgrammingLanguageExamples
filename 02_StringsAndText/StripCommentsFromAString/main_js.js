// Rosetta Code: Strip comments from a string - https://rosettacode.org/wiki/Strip_comments_from_a_string
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data (the markers are a parameter, console.log replaces alert). See ATTRIBUTION.md.
function stripComments(s, chars) {
  var re1 = /^\s+|\s+$/g;  // Strip leading and trailing spaces
  var re2 = new RegExp('\\s*[' + chars + '].+$', 'g'); // Strip everything after a marker to the end of the line, including preceding spaces
  return s.replace(re1,'').replace(re2,'');
}

var s = 'apples ; pears # and bananas';

console.log(stripComments(s, ';#'));
console.log(stripComments(s, '!'));
