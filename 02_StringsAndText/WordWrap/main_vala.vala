// Rosetta Code: Word wrap - https://rosettacode.org/wiki/Word_wrap
// Transliterated from main_go.go (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
string wrap (string text, int line_width) {
    string[] words = text.split (" ");
    var wrapped = new StringBuilder (words[0]);
    int space_left = line_width - words[0].length;
    for (int i = 1; i < words.length; i++) {
        string word = words[i];
        if (word.length + 1 > space_left) {
            wrapped.append ("\n");
            wrapped.append (word);
            space_left = line_width - word.length;
        } else {
            wrapped.append (" ");
            wrapped.append (word);
            space_left -= 1 + word.length;
        }
    }
    return wrapped.str;
}

void main () {
    string txt = "Reformat the single paragraph in 'text' to fit in lines of no more than 'width' columns, and return a new string containing the entire wrapped paragraph.  As with wrap(), tabs are expanded and other whitespace characters converted to space.  See TextWrapper class for available keyword args to customize wrapping behaviour.";
    print ("%s\n\n", wrap (txt, 75));
    print ("%s\n\n", wrap (txt, 45));
    print ("%s\n", wrap (txt, 85));
}
