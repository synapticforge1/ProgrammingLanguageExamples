// Rosetta Code: Text processing/2 - https://rosettacode.org/wiki/Text_processing/2
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void main() {
    var file = FileStream.open("rsc/readings.txt", "r");
    if (file == null) {
        stderr.printf("cannot open rsc/readings.txt\n");
        return;
    }

    int count = 0;
    int invalid = 0;
    int all_good = 0;
    var date_map = new HashTable<string, int?> (str_hash, str_equal);
    var order = new GLib.List<string> (); // dates in first-seen order

    string? line = file.read_line();
    while (line != null) {
        count++;
        string[] fields = line.strip().split_set(" \t\r", -1);
        string[] parts = {};
        foreach (unowned string f in fields) {
            if (f != "") parts += f;
        }
        if (parts.length == 49) {
            string date = parts[0];
            int? n = date_map.lookup(date);
            if (n == null) {
                order.append(date);
                date_map.insert(date, 1);
            } else {
                date_map.insert(date, n + 1);
            }
            int good = 0;
            for (int i = 2; i < parts.length; i += 2) {
                if (int.parse(parts[i]) >= 1) good++;
            }
            if (good == 24) all_good++;
        } else {
            invalid++;
        }
        line = file.read_line();
    }

    print("File = rsc/readings.txt\n");
    print("\nDuplicated dates:\n");
    foreach (unowned string d in order) {
        int? n = date_map.lookup(d);
        if (n > 1) print("  %s (%d times)\n", d, n);
    }
    print("\nTotal number of records   : %d\n", count);
    print("Number of invalid records : %d (%.2f%%)\n", invalid, (double) invalid / count * 100.0);
    print("Number which are all good : %d (%.2f%%)\n", all_good, (double) all_good / count * 100.0);
}
