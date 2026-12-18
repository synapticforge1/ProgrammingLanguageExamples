// Rosetta Code: Rename a file - https://rosettacode.org/wiki/Rename_a_file
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D82): works in a fresh work_vala/ copy of docs/ (removed at the end) so the folder stays unchanged, and skips the filesystem root (needs administrator rights). Removal of the work folder is retried too (Windows can briefly hold a deleted file).

void remove_all (string path) throws Error {
    if (FileUtils.test (path, FileTest.IS_DIR)) {
        var d = Dir.open (path);
        string? name;
        while ((name = d.read_name ()) != null) {
            remove_all (Path.build_filename (path, name));
        }
    }
    if (FileUtils.test (path, FileTest.EXISTS)) {
        FileUtils.remove (path);
    }
}

// Remove the work folder, retrying while it is still there (the folder is on the Windows drive, which can briefly hold a deleted file).
void remove_work () throws Error {
    for (int attempt = 0; attempt < 50; attempt++) {
        try {
            remove_all ("work_vala");
        } catch (Error e) {
        }
        if (!FileUtils.test ("work_vala", FileTest.EXISTS)) {
            return;
        }
        Thread.usleep (20000);
    }
    throw new FileError.FAILED ("cannot remove work_vala");
}

void main () {
    try {
        remove_work ();
        DirUtils.create_with_parents ("work_vala/docs", 0755);
        uint8[] data;
        FileUtils.get_data ("docs/input.txt", out data);
        FileUtils.set_data ("work_vala/docs/input.txt", data);

        FileUtils.rename ("work_vala/docs/input.txt", "work_vala/docs/output.txt");
        print ("Renamed docs/input.txt to docs/output.txt\n");
        FileUtils.rename ("work_vala/docs", "work_vala/mydocs");
        print ("Renamed docs to mydocs\n");
        print ("mydocs/output.txt exists: %s\n", FileUtils.test ("work_vala/mydocs/output.txt", FileTest.EXISTS) ? "true" : "false");
        remove_work ();
        print ("Filesystem root: skipped (needs administrator rights)\n");
    } catch (Error e) {
        stderr.printf ("Error: %s\n", e.message);
    }
}
