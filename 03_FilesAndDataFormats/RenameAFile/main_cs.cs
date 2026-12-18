// Rosetta Code: Rename a file - https://rosettacode.org/wiki/Rename_a_file
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed (D82): works in a fresh work_cs/ copy of docs/ (removed at the end) so the folder stays unchanged, and skips the filesystem root (needs administrator rights). Windows can briefly lock a just-written directory, so its rename is retried. Removal of the work folder is retried too (Windows can briefly hold a deleted file).
using System;
using System.IO;
using System.Threading;

// Remove the work folder, retrying while it is still there (Windows can briefly hold a deleted file).
static void RemoveWork()
{
    for (int attempt = 0; attempt < 50; attempt++)
    {
        try { if (Directory.Exists("work_cs")) Directory.Delete("work_cs", true); } catch (IOException) { } catch (UnauthorizedAccessException) { }
        if (!Directory.Exists("work_cs")) return;
        Thread.Sleep(20);
    }
    throw new IOException("cannot remove work_cs");
}

RemoveWork();
Directory.CreateDirectory("work_cs/docs");
File.Copy("docs/input.txt", "work_cs/docs/input.txt");

File.Move("work_cs/docs/input.txt", "work_cs/docs/output.txt");
Console.WriteLine("Renamed docs/input.txt to docs/output.txt");
for (int attempt = 0; ; attempt++)
{
    try { Directory.Move("work_cs/docs", "work_cs/mydocs"); break; }
    catch (IOException) when (attempt < 100) { Thread.Sleep(20); }
    catch (UnauthorizedAccessException) when (attempt < 100) { Thread.Sleep(20); }
}
Console.WriteLine("Renamed docs to mydocs");
Console.WriteLine("mydocs/output.txt exists: " + (File.Exists("work_cs/mydocs/output.txt") ? "true" : "false"));
RemoveWork();
Console.WriteLine("Filesystem root: skipped (needs administrator rights)");
