// Rosetta Code: Create a file - https://rosettacode.org/wiki/Create_a_file
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to work in work_cs/ and skip the root (D82); removal retries (Windows can briefly hold a deleted file). See ATTRIBUTION.md.
using System;
using System.IO;
using System.Threading;

// Windows can briefly hold a deleted file, so removal retries.
static void RemoveWork()
{
    for (int i = 0; i < 50 && Directory.Exists("work_cs"); i++)
    {
        try { Directory.Delete("work_cs", true); } catch (IOException) { } catch (UnauthorizedAccessException) { }
        if (Directory.Exists("work_cs")) Thread.Sleep(20);
    }
}

RemoveWork();
Directory.CreateDirectory("work_cs");

Directory.CreateDirectory("work_cs/docs");
Console.WriteLine("docs successfully created");
File.Create("work_cs/output.txt").Dispose();
Console.WriteLine("output.txt successfully created");

Console.WriteLine("Filesystem root skipped (D82): creating files there needs administrator rights");
RemoveWork();
