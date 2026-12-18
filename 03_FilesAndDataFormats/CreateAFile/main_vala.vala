// Rosetta Code: Create a file - https://rosettacode.org/wiki/Create_a_file
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in work_vala/ and skips the filesystem root (D82); removal retries (Windows can briefly hold a deleted file).
// Windows can briefly hold a deleted file, so removal retries.
void remove_work () {
    for (int i = 0; i < 50; i++) {
        FileUtils.remove ("work_vala/output.txt");
        DirUtils.remove ("work_vala/docs");
        DirUtils.remove ("work_vala");
        if (!FileUtils.test ("work_vala", FileTest.EXISTS)) return;
        Thread.usleep (20000);
    }
}

void main () {
    remove_work ();
    if (DirUtils.create_with_parents ("work_vala", 0755) != 0) {
        stderr.printf ("Unable to create work_vala\n");
        return;
    }

    string[] dir_paths = { "docs" };
    string[] file_paths = { "output.txt" };

    foreach (var path in dir_paths) {
        if (DirUtils.create ("work_vala/" + path, 0755) == 0) {
            print ("%s successfully created\n", path);
        } else {
            print ("%s already exists\n", path);
        }
    }
    foreach (var path in file_paths) {
        try {
            FileUtils.set_contents ("work_vala/" + path, "");
            print ("%s successfully created\n", path);
        } catch (FileError e) {
            print ("%s already exists\n", path);
        }
    }

    print ("Filesystem root skipped (D82): creating files there needs administrator rights\n");
    remove_work ();
}
