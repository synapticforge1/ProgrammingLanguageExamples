// Rosetta Code: Secure temporary file - https://rosettacode.org/wiki/Secure_temporary_file
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
void main () {
    // FileUtils.open_tmp is GLib's mkstemp: it creates the file exclusively in the temp folder and returns it open
    string name;
    int fd;
    try {
        fd = FileUtils.open_tmp ("example_XXXXXX.tmp", out name);
    } catch (FileError e) {
        stderr.printf ("cannot create a temporary file: %s\n", e.message);
        return;
    }
    print ("Temporary file created exclusively - Exists: %s\n", FileUtils.test (name, FileTest.EXISTS) ? "true" : "false");

    FileStream f = FileStream.fdopen (fd, "w+");
    f.puts ("Hello, temporary file");
    f.flush ();
    f.seek (0, FileSeek.SET);
    char[] buf = new char[64];
    string? back = f.gets (buf);
    print ("Wrote and read back: %s\n", back);
    f = null;

    FileUtils.remove (name);
    print ("Cleanup Check - Exists: %s\n", FileUtils.test (name, FileTest.EXISTS) ? "true" : "false");
}
