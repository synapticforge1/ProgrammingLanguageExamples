// Rosetta Code: Truncate a file - https://rosettacode.org/wiki/Truncate_a_file
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// GLib has no truncate call, so the C library's truncate() is declared directly.
[CCode (cname = "truncate", cheader_filename = "unistd.h")]
extern int c_truncate (string path, long length);

void remove_all (string path) {
    if (FileUtils.test (path, FileTest.IS_DIR)) {
        try {
            var d = Dir.open (path);
            string? name;
            while ((name = d.read_name ()) != null) {
                remove_all (Path.build_filename (path, name));
            }
        } catch (Error e) {
            stderr.printf ("Error: %s\n", e.message);
        }
    }
    if (FileUtils.test (path, FileTest.EXISTS)) {
        FileUtils.remove (path);
    }
}

// retries removal (Windows can briefly hold a deleted file)
void remove_work () {
    for (int i = 0; i < 50; i++) {
        remove_all ("work_vala");
        if (!FileUtils.test ("work_vala", FileTest.EXISTS)) {
            return;
        }
        Thread.usleep (20000);
    }
    error ("cannot remove work_vala");
}

int64 file_size (string path) {
    try {
        uint8[] data;
        FileUtils.get_data (path, out data);
        return data.length;
    } catch (Error e) {
        return -1;
    }
}

void truncate_file (string name, int64 new_size) {
    if (!FileUtils.test (name, FileTest.IS_REGULAR)) {
        print ("File not found\n");
        return;
    }
    if (new_size >= file_size (name)) {
        print ("Requested file size isn't less than existing size\n");
        return;
    }
    if (c_truncate (name, (long) new_size) != 0) {
        print ("truncate failed\n");
        return;
    }
    print ("Truncated test.txt to %lld bytes\n", new_size);
}

void main () {
    try {
        remove_work ();
        DirUtils.create_with_parents ("work_vala", 0755);
        string path = "work_vala/test.txt";
        uint8[] data;
        FileUtils.get_data ("rsc/test.txt", out data);
        FileUtils.set_data (path, data);

        print ("before: test.txt has %lld bytes\n", file_size (path));
        truncate_file (path, 10);
        string text;
        FileUtils.get_contents (path, out text);
        print ("after: test.txt has %lld bytes: %s\n", file_size (path), text);
        truncate_file (path, 10);
        truncate_file ("work_vala/missing.txt", 5);
        remove_work ();
    } catch (Error e) {
        stderr.printf ("Error: %s\n", e.message);
    }
}
