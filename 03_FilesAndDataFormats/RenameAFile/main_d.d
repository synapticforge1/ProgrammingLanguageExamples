// Rosetta Code: Rename a file - https://rosettacode.org/wiki/Rename_a_file
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed (D82): works in a fresh work_d/ copy of docs/ (removed at the end) so the folder stays unchanged, and skips the filesystem root (needs administrator rights). Windows can briefly lock a just-written directory, so its rename is retried. Removal of the work folder is retried too (Windows can briefly hold a deleted file).
import core.thread : Thread;
import core.time : msecs;
import std.file;
import std.stdio;

// Remove the work folder, retrying while it is still there (Windows can briefly hold a deleted file).
void removeWork()
{
    foreach (attempt; 0 .. 50)
    {
        try { if (exists("work_d")) rmdirRecurse("work_d"); } catch (FileException e) { }
        if (!exists("work_d")) return;
        Thread.sleep(20.msecs);
    }
    throw new Exception("cannot remove work_d");
}

void main()
{
    removeWork();
    mkdirRecurse("work_d/docs");
    std.file.copy("docs/input.txt", "work_d/docs/input.txt");

    std.file.rename("work_d/docs/input.txt", "work_d/docs/output.txt");
    writeln("Renamed docs/input.txt to docs/output.txt");
    for (int attempt = 0; ; attempt++)
    {
        try { std.file.rename("work_d/docs", "work_d/mydocs"); break; }
        catch (FileException e) { if (attempt >= 100) throw e; Thread.sleep(20.msecs); }
    }
    writeln("Renamed docs to mydocs");
    writeln("mydocs/output.txt exists: ", exists("work_d/mydocs/output.txt") ? "true" : "false");
    removeWork();
    writeln("Filesystem root: skipped (needs administrator rights)");
}
