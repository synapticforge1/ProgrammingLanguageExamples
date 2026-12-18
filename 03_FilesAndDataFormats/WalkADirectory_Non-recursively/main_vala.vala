// Rosetta Code: Walk a directory/Non-recursively - https://rosettacode.org/wiki/Walk_a_directory/Non-recursively
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void main() {
    var names = new GLib.List<string>();
    try {
        var dir = Dir.open("rsc", 0);
        string? name;
        while ((name = dir.read_name()) != null) {
            if (name.has_suffix(".mp3")) {
                names.append(name);
            }
        }
    } catch (FileError e) {
        stderr.printf("%s\n", e.message);
        return;
    }
    // strcmp compares bytes (ordinal order)
    names.sort((a, b) => GLib.strcmp(a, b));
    foreach (var n in names) {
        print("%s\n", n);
    }
}
