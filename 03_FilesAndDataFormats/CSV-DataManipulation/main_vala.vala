// Rosetta Code: CSV data manipulation - https://rosettacode.org/wiki/CSV_data_manipulation
// Transliterated from main_go.go (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in work_vala/ on a copy of rsc/data.csv (D82); removal retries (Windows can briefly hold a deleted file).
// Windows can briefly hold a deleted file, so removal retries.
void remove_work () {
    for (int i = 0; i < 50; i++) {
        FileUtils.remove ("work_vala/data.csv");
        FileUtils.remove ("work_vala/data_revised.csv");
        DirUtils.remove ("work_vala");
        if (!FileUtils.test ("work_vala", FileTest.EXISTS)) return;
        Thread.usleep (20000);
    }
    DirUtils.remove ("work_vala");
    if (FileUtils.test ("work_vala", FileTest.EXISTS)) error ("cannot remove work_vala");
}

// sum of a row of integers, or "NA" when a cell is not a number
string sum_row (string[] row) {
    int64 total = 0;
    foreach (var cell in row) {
        int64 x;
        if (!int64.try_parse (cell.strip (), out x)) return "NA";
        total += x;
    }
    return total.to_string ();
}

void main () {
    remove_work ();
    if (DirUtils.create_with_parents ("work_vala", 0755) != 0) {
        stderr.printf ("Unable to create work_vala\n");
        return;
    }
    try {
        string sample;
        FileUtils.get_contents ("rsc/data.csv", out sample);
        FileUtils.set_contents ("work_vala/data.csv", sample);

        string text;
        FileUtils.get_contents ("work_vala/data.csv", out text);
        var result = new StringBuilder ();
        bool first = true;
        foreach (var raw in text.strip ().split ("\n")) {
            string line = raw.strip ();
            string extra = first ? "SUM" : sum_row (line.split (","));
            first = false;
            result.append (line + "," + extra + "\n");
        }
        FileUtils.set_contents ("work_vala/data_revised.csv", result.str);

        string back;
        FileUtils.get_contents ("work_vala/data_revised.csv", out back);
        print ("%s", back);
    } catch (FileError e) {
        stderr.printf ("%s\n", e.message);
    }
    remove_work ();
}
