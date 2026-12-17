// Rosetta Code: Reflection/Get source - https://rosettacode.org/wiki/Reflection/Get_source
// Transliterated from main_go.go (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Vala has no run-time reflection of source text (D73), so the program reads its own source file, main_vala.vala,
// finds the definition of some_func and prints its name, file, line and source text.
void some_func () {
    print ("some_func called\n");
}

void main () {
    string text;
    try {
        FileUtils.get_contents ("main_vala.vala", out text);
    } catch (FileError e) {
        print ("cannot read the source file\n");
        return;
    }
    bool found = false;
    int n = 0;
    foreach (unowned string line in text.split ("\n")) {
        n++;
        if (!found && line.has_prefix ("void some_func (")) {
            found = true;
            print ("Name of function : some_func\nName of file     : main_vala.vala\nLine number      : %d\nSource           :\n", n);
        }
        if (found) {
            print ("%s\n", line);
            if (line.has_prefix ("}")) {
                break;
            }
        }
    }
}
