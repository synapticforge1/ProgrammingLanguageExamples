// Rosetta Code: Remove lines from a file - https://rosettacode.org/wiki/Remove_lines_from_a_file
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// RemoveLines is the RC code; Main copies rsc/input_original.txt into a fresh work_cs/ folder (D82), prints, removes 3 lines from line 2, prints again and cleans up (retries removal: Windows can briefly hold a deleted file); PrintFile is new.
using System;
using System.IO;
using System.Linq;

public class Rosetta
{
    public static void Main()
    {
        RemoveWork();
        Directory.CreateDirectory("work_cs");
        File.Copy("rsc/input_original.txt", "work_cs/input.txt");
        PrintFile("work_cs/input.txt", "before removal");
        RemoveLines("work_cs/input.txt", start: 2, count: 3);
        PrintFile("work_cs/input.txt", "after removal of 3 lines starting from the second");
        RemoveWork();
    }

    // Windows can briefly hold a deleted file: retry the removal up to 50 times, 20 ms apart.
    static void RemoveWork()
    {
        for (int i = 0; i < 50; i++)
        {
            try { if (Directory.Exists("work_cs")) Directory.Delete("work_cs", true); } catch (IOException) { } catch (UnauthorizedAccessException) { }
            if (!Directory.Exists("work_cs")) return;
            System.Threading.Thread.Sleep(20);
        }
        throw new IOException("cannot remove work_cs");
    }

    static void RemoveLines(string filename, int start, int count = 1) =>
        File.WriteAllLines(filename, File.ReadAllLines(filename)
            .Where((line, index) => index < start - 1 || index >= start + count - 1));

    static void PrintFile(string filename, string message)
    {
        Console.WriteLine("\nContents of " + Path.GetFileName(filename) + " " + message + ":");
        foreach (var line in File.ReadAllLines(filename))
            Console.WriteLine(line.Trim());
    }
}
