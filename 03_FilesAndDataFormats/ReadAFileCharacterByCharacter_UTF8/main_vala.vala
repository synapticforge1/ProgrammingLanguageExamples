// Rosetta Code: Read a file character by character/UTF8 - https://rosettacode.org/wiki/Read_a_file_character_by_character/UTF8
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void main () {
    string text;
    try {
        FileUtils.get_contents ("rsc/input.txt", out text);
    } catch (FileError e) {
        print ("An error occurred: %s\n", e.message);
        return;
    }

    // One UTF-8 character (Unicode code point) at a time.
    int i = 0;
    unichar c;
    while (text.get_next_char (ref i, out c)) {
        print ("%s\n", c.to_string ());
    }
}
