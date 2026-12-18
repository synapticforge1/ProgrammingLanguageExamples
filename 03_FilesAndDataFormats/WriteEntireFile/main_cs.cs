// Rosetta Code: Write entire file - https://rosettacode.org/wiki/Write_entire_file
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed (D82): works in a fresh work_cs/ folder and removes it at the end, so the example folder stays unchanged. Retries removal (Windows can briefly hold a deleted file).
using System;
using System.IO;
using System.Threading;

Console.OutputEncoding = new System.Text.UTF8Encoding(false);
// Remove the work folder, retrying while it still exists (Windows can briefly hold a deleted file).
static void RemoveWork()
{
    for (int i = 0; i < 50 && Directory.Exists("work_cs"); i++)
    {
        try { Directory.Delete("work_cs", true); } catch (IOException) { Thread.Sleep(20); }
    }
    if (Directory.Exists("work_cs")) throw new IOException("cannot remove work_cs");
}

RemoveWork();
Directory.CreateDirectory("work_cs");

System.IO.File.WriteAllText("work_cs/filename.txt", "Old content, longer than the new text.");
Console.WriteLine($"wrote filename.txt ({new FileInfo("work_cs/filename.txt").Length} bytes)");

System.IO.File.WriteAllText("work_cs/filename.txt", "Sample text.");
Console.WriteLine($"overwrote filename.txt ({new FileInfo("work_cs/filename.txt").Length} bytes)");

Console.WriteLine("read back: " + System.IO.File.ReadAllText("work_cs/filename.txt"));
RemoveWork();
