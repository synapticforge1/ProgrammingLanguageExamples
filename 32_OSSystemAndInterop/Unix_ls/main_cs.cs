// Rosetta Code: Unix/ls - https://rosettacode.org/wiki/Unix/ls
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to top-level statements and ordinal sorting. See ATTRIBUTION.md.
using System;
using System.IO;
using System.Linq;

foreach (var name in new DirectoryInfo(".").EnumerateFileSystemInfos("*", SearchOption.TopDirectoryOnly)
             .Select(f => f.Name).OrderBy(n => n, StringComparer.Ordinal))
{
    Console.WriteLine(name);
}
