// Rosetta Code: Text processing/Max licenses in use - https://rosettacode.org/wiki/Text_processing/Max_licenses_in_use
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void main() {
    string text;
    try {
        FileUtils.get_contents("rsc/mlijobs.txt", out text);
    } catch (FileError e) {
        stderr.printf("%s\n", e.message);
        return;
    }
    int out_count = 0, max_out = -1;
    string[] max_times = {};
    foreach (string job in text.split("\n")) {
        if (job.strip() == "") continue;
        out_count += job.contains("OUT") ? 1 : -1;
        if (out_count > max_out) {
            max_out = out_count;
            max_times = {};
        }
        if (out_count == max_out) {
            max_times += Regex.split_simple("\\s+", job.strip())[3];
        }
    }
    print("Maximum simultaneous license use is %d at the following times:\n", max_out);
    print("  %s\n", string.joinv("\n  ", max_times));
}
