// Rosetta Code: Write float arrays to a text file - https://rosettacode.org/wiki/Write_float_arrays_to_a_text_file
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in work_vala/ (D82); valac links without -lm, so sqrt is a Newton iteration; removal retries (Windows can briefly hold a deleted file).
// Windows can briefly hold a deleted file, so removal retries.
void remove_work () {
    for (int i = 0; i < 50; i++) {
        FileUtils.remove ("work_vala/sqrt.dat");
        DirUtils.remove ("work_vala");
        if (!FileUtils.test ("work_vala", FileTest.EXISTS)) return;
        Thread.usleep (20000);
    }
}

// valac does not link libm, so Math.sqrt is an undefined reference: Newton iteration instead.
double newton_sqrt (double v) {
    double g = v / 2;
    for (int i = 0; i < 100; i++) {
        g = 0.5 * (g + v / g);
    }
    return g;
}

void main () {
    remove_work ();
    if (DirUtils.create_with_parents ("work_vala", 0755) != 0) {
        stderr.printf ("Unable to create work_vala\n");
        return;
    }

    double[] x = { 1, 2, 3, 1e11 };
    var sb = new StringBuilder ();
    foreach (double v in x) {
        sb.append ("%.3g\t%.5g\n".printf (v, newton_sqrt (v)));
    }
    try {
        FileUtils.set_contents ("work_vala/sqrt.dat", sb.str);
        // check: read the file back and print it
        string back;
        FileUtils.get_contents ("work_vala/sqrt.dat", out back);
        print ("%s", back);
    } catch (FileError e) {
        stderr.printf ("%s\n", e.message);
    }
    remove_work ();
}
