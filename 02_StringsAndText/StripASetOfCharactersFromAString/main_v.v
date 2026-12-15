// Rosetta Code: Strip a set of characters from a string - https://rosettacode.org/wiki/Strip_a_set_of_characters_from_a_string
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fn main() {
    println(stripchars("She was a soul stripper. She took my heart!","aei"))
}

fn stripchars(str string, charstrip string) string {
    mut newstr := str
    for element in charstrip {newstr = newstr.replace(element.ascii_str(), '')}
    return newstr
}
