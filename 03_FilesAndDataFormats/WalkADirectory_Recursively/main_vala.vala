// Rosetta Code: Walk a directory/Recursively - https://rosettacode.org/wiki/Walk_a_directory/Recursively
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void walk(string dir, string rel, ref GLib.List<string> found) {
    try {
        var d = Dir.open(dir, 0);
        string? name;
        while ((name = d.read_name()) != null) {
            string sub = dir + "/" + name;
            string shown = (rel == "") ? name : rel + "/" + name;
            if (FileUtils.test(sub, FileTest.IS_DIR)) {
                walk(sub, shown, ref found);
            } else if (name.has_suffix(".mp3")) {
                found.append(shown);
            }
        }
    } catch (FileError e) {
        stderr.printf("%s\n", e.message);
    }
}

void main() {
    var found = new GLib.List<string>();
    walk("rsc/music", "", ref found);
    // strcmp compares bytes (ordinal order)
    found.sort((a, b) => GLib.strcmp(a, b));
    foreach (var n in found) {
        print("%s\n", n);
    }
}
