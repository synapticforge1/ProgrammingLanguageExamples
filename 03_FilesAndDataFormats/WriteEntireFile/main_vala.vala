// Rosetta Code: Write entire file - https://rosettacode.org/wiki/Write_entire_file
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D82): works in a fresh work_vala/ folder and removes it at the end, so the example folder stays unchanged. Retries removal (Windows can briefly hold a deleted file).
// Remove the work folder, retrying while it still exists (Windows can briefly hold a deleted file).
void remove_work() {
    for (int i = 0; i < 50; i++) {
        FileUtils.remove("work_vala/filename.txt");
        DirUtils.remove("work_vala");
        if (!FileUtils.test("work_vala", FileTest.EXISTS)) return;
        Thread.usleep(20000);
    }
    stderr.printf("cannot remove work_vala\n");
    Process.exit(1);
}

void main() {
    remove_work();
    DirUtils.create_with_parents("work_vala", 0755);
    string path = "work_vala/filename.txt";

    string text = "Old content, longer than the new text.";
    try {
        FileUtils.set_contents(path, text);
    } catch (FileError e) {
        stderr.printf("%s\n", e.message);
        Process.exit(1);
    }
    print("wrote filename.txt (%d bytes)\n", text.length);

    text = "Sample text.";
    try {
        FileUtils.set_contents(path, text);
    } catch (FileError e) {
        stderr.printf("%s\n", e.message);
        Process.exit(1);
    }
    print("overwrote filename.txt (%d bytes)\n", text.length);

    string back;
    try {
        FileUtils.get_contents(path, out back);
    } catch (FileError e) {
        stderr.printf("%s\n", e.message);
        Process.exit(1);
    }
    print("read back: %s\n", back);

    remove_work();
}
