// Rosetta Code: Reflection/Get source - https://rosettacode.org/wiki/Reflection/Get_source
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to print the file's base name, not its full path. See ATTRIBUTION.md.
using System.Diagnostics;
using System.IO;

var frame = new StackTrace(true).GetFrame(0)!;
Console.WriteLine($"Method      = {frame.GetMethod()!.Name}");
Console.WriteLine($"File        = {Path.GetFileName(frame.GetFileName())}");
Console.WriteLine($"Line:column = {frame.GetFileLineNumber()}:{frame.GetFileColumnNumber()}");
