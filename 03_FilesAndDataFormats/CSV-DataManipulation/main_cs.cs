// Rosetta Code: CSV data manipulation - https://rosettacode.org/wiki/CSV_data_manipulation
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to work in work_cs/ on a copy of rsc/data.csv and print the result (D82); removal retries (Windows can briefly hold a deleted file). See ATTRIBUTION.md.
using System;
using System.IO;
using System.Linq;
using System.Threading;

// Windows can briefly hold a deleted file, so removal retries.
static void RemoveWork()
{
    for (int i = 0; i < 50 && Directory.Exists("work_cs"); i++)
    {
        try { Directory.Delete("work_cs", true); } catch (IOException) { } catch (UnauthorizedAccessException) { }
        if (Directory.Exists("work_cs")) Thread.Sleep(20);
    }
    if (Directory.Exists("work_cs")) Directory.Delete("work_cs", true);
}

RemoveWork();
Directory.CreateDirectory("work_cs");
File.Copy("rsc/data.csv", "work_cs/test_in.csv");

var input = File.ReadAllLines("work_cs/test_in.csv");
var output = input.Select((line, i) =>
{
    if (i == 0)
        return line + ",SUM";
    var sum = line.Split(',').Select(int.Parse).Sum();
    return line + "," + sum;
}).ToArray();
File.WriteAllLines("work_cs/test_out.csv", output);

var stdout = new StreamWriter(Console.OpenStandardOutput()) { NewLine = "\n" };
foreach (var line in File.ReadAllLines("work_cs/test_out.csv"))
    stdout.WriteLine(line);
stdout.Flush();

RemoveWork();
