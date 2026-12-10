// Rosetta Code: Text processing/1 - https://rosettacode.org/wiki/Text_processing/1
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void main () {
    string text;
    try {
        FileUtils.get_contents ("rsc/readings.txt", out text);
    } catch (FileError e) {
        stderr.printf ("Can't open rsc/readings.txt\n");
        Process.exit (1);
    }

    double grand_total = 0.0;
    int readings = 0;
    string date = "";
    int run = 0;
    int max_run = -1;
    string finish_line = "";

    foreach (unowned string raw in text.split ("\n")) {
        string[] fields = {};
        foreach (unowned string f in raw.split_set (" \t\r")) {
            if (f != "") {
                fields += f;
            }
        }
        if (fields.length == 0) {
            continue;
        }
        date = fields[0];
        if (fields.length == 49) {
            int accept = 0;
            double total = 0.0;
            for (int i = 1; i < fields.length; i += 2) {
                if (int.parse (fields[i + 1]) >= 1) {
                    accept++;
                    total += double.parse (fields[i]);
                    if (run > max_run) {
                        max_run = run;
                        finish_line = date;
                    }
                    run = 0;
                } else {
                    run++;
                }
            }
            grand_total += total;
            readings += accept;
            double avg = accept > 0 ? total / accept : 0.0;
            print ("Line:  %s  Reject: %2d  Accept: %2d  Line_tot: %7.3f  Line_avg: %7.3f\n",
                   date, 24 - accept, accept, total, avg);
        } else {
            print ("Line:  %s does not have 49 fields and has been ignored\n", date);
        }
    }

    if (run > max_run) {
        max_run = run;
        finish_line = date;
    }

    double average = readings > 0 ? grand_total / readings : 0.0;
    print ("\nFile     = readings.txt\n");
    print ("Total    = %7.3f\n", grand_total);
    print ("Readings = %d\n", readings);
    print ("Average  = %-7.3f\n", average);
    print ("\nMaximum run of %d consecutive false readings\n", max_run);
    print ("ends at line starting with date: %s\n", finish_line);
}
