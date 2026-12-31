// Rosetta Code: Text processing/Max licenses in use - https://rosettacode.org/wiki/Text_processing/Max_licenses_in_use
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
int outCount = 0, maxOut = -1;
var maxTimes = new List<string>();
foreach (var job in File.ReadLines("rsc/mlijobs.txt"))
{
    outCount += job.Contains("OUT") ? 1 : -1;
    if (outCount > maxOut)
    {
        maxOut = outCount;
        maxTimes = new List<string>();
    }
    if (outCount == maxOut)
        maxTimes.Add(job.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries)[3]);
}
Console.WriteLine($"Maximum simultaneous license use is {maxOut} at the following times:");
Console.WriteLine("  " + string.Join("\n  ", maxTimes));
