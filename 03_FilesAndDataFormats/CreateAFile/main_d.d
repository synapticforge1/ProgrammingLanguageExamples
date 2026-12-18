// Rosetta Code: Create a file - https://rosettacode.org/wiki/Create_a_file
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to work in work_d/ and skip the root (D82); removal retries (Windows can briefly hold a deleted file). See ATTRIBUTION.md.
import std.stdio;
import std.file;
import std.path;
import core.thread : Thread;
import core.time : msecs;

// Windows can briefly hold a deleted file, so removal retries.
void removeWork() {
    foreach (i; 0 .. 50) {
        try { if (exists("work_d")) rmdirRecurse("work_d"); } catch (Exception e) {}
        if (!exists("work_d")) return;
        Thread.sleep(20.msecs);
    }
}

// only the work folder is used: the filesystem root needs administrator rights
string[] genName(string name) {
    return ["work_d" ~ dirSeparator ~ name];
}

void testCreate(string filename, string dirname) {
    // dirs:
    foreach (dn; genName(dirname))
        try {
            mkdir(dn);
            writefln("%s successfully created", dirname);
        } catch (Exception e) {
            writeln(e.msg);
        }
    // files:
    foreach (fn; genName(filename))
        try {
            std.file.write(fn, cast(void[]) null);
            writefln("%s successfully created", filename);
        } catch (Exception e) {
            writeln(e.msg);
        }
}

void main() {
    removeWork();
    mkdirRecurse("work_d");
    testCreate("output.txt", "docs");
    writeln("Filesystem root skipped (D82): creating files there needs administrator rights");
    removeWork();
}
