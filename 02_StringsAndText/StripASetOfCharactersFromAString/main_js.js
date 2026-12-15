// Rosetta Code: Strip a set of characters from a string - https://rosettacode.org/wiki/Strip_a_set_of_characters_from_a_string
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
function stripchars(string, chars) {
  return string.replace(RegExp('['+chars+']','g'), '');
}

console.log(stripchars("She was a soul stripper. She took my heart!", "aei"));
