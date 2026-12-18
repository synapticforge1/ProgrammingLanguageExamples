// Rosetta Code: Secure temporary file - https://rosettacode.org/wiki/Secure_temporary_file
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated for Phobos (the solution uses Tango's TempFile, which is gone) and the shared output. See ATTRIBUTION.md.
// Phobos has no mkstemp: the file is opened with mode "wx+" (fopen's exclusive create) under a random name, and a name collision picks a new name.
import std.stdio;
import std.file : tempDir, exists, remove, readText;
import std.path : buildPath;
import std.uuid : randomUUID;
import std.conv : to;

void main() {
    // create a temporary file exclusively: "x" fails if the name already exists
    string path;
    File f;
    foreach (i; 0 .. 100) {
        path = buildPath(tempDir(), "example_" ~ randomUUID().toString()[0 .. 8] ~ ".tmp");
        try {
            f.open(path, "wx+");
            break;
        } catch (Exception e) {
            if (i == 99) throw e;
        }
    }
    writefln("Temporary file created exclusively - Exists: %s", exists(path));

    f.write("Hello, temporary file");
    f.close();
    writefln("Wrote and read back: %s", readText(path));

    remove(path);
    writefln("Cleanup Check - Exists: %s", exists(path));
}
