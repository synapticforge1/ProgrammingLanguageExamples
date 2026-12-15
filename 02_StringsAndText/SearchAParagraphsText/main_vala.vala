// Rosetta Code: Search in paragraph's text - https://rosettacode.org/wiki/Search_in_paragraph's_text
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void main() {
    string text;
    try {
        FileUtils.get_contents("rsc/Traceback.txt", out text);
    } catch (FileError e) {
        stderr.printf("%s\n", e.message);
        return;
    }
    string raw_text = text.replace("\r\n", "\n");
    foreach (string p in raw_text.split("\n\n")) {
        if (p.contains("SystemError")) {
            int index = p.index_of("Traceback (most recent call last):");
            if (index != -1) {
                print("%s\n", p.substring(index));
                print("----------------\n");
            }
        }
    }
}
