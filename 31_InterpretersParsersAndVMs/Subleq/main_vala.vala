// Rosetta Code: Subleq - https://rosettacode.org/wiki/Subleq
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void subleq(int[] a) {
    int i = 0;
    while (i >= 0) {
        if (a[i] == -1) {
            a[a[i + 1]] = stdin.getc();
        } else if (a[i + 1] == -1) {
            print("%c", (char) a[a[i]]);
        } else {
            a[a[i + 1]] -= a[a[i]];
            if (a[a[i + 1]] <= 0) {
                i = a[i + 2];
                continue;
            }
        }
        i += 3;
    }
}

void main() {
    string text;
    try {
        FileUtils.get_contents("rsc/subleqCode.txt", out text);
    } catch (FileError e) {
        stderr.printf("%s\n", e.message);
        return;
    }
    // rsc/subleqCode.txt: the number of words, then the words
    string[] words = text.split_set(" \t\r\n");
    int[] mem = {};
    bool first = true;
    foreach (string w in words) {
        if (w == "") continue;
        if (first) { first = false; continue; }
        mem += int.parse(w);
    }
    subleq(mem);
}
