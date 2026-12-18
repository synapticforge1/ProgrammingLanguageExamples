// Rosetta Code: Write entire file - https://rosettacode.org/wiki/Write_entire_file
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed (D82): works in a fresh work_d/ folder and removes it at the end, so the example folder stays unchanged. Retries removal (Windows can briefly hold a deleted file).
import std.stdio;
import std.file : exists, mkdirRecurse, rmdirRecurse, getSize, readText, FileException;
import core.thread : Thread;
import core.time : msecs;

// Remove the work folder, retrying while it still exists (Windows can briefly hold a deleted file).
void removeWork() {
    foreach (i; 0 .. 50) {
        if (!exists("work_d")) return;
        try { rmdirRecurse("work_d"); } catch (FileException e) { Thread.sleep(20.msecs); }
    }
    throw new Exception("cannot remove work_d");
}

void main() {
    removeWork();
    mkdirRecurse("work_d");

    {
        auto file = File("work_d/filename.txt", "wb");
        file.write("Old content, longer than the new text.");
    }
    writeln("wrote filename.txt (", getSize("work_d/filename.txt"), " bytes)");

    {
        auto file = File("work_d/filename.txt", "wb");
        file.write("Sample text.");
    }
    writeln("overwrote filename.txt (", getSize("work_d/filename.txt"), " bytes)");

    writeln("read back: ", readText("work_d/filename.txt"));
    removeWork();
}
