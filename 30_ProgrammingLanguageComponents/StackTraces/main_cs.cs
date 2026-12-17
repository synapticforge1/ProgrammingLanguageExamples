// Rosetta Code: Stack traces - https://rosettacode.org/wiki/Stack_traces
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to print class.method, the base file name and the line of each frame (new StackTrace(true)) instead of the full text, which holds machine paths. See ATTRIBUTION.md.
using System;
using System.Diagnostics;
using System.IO;

class Program
{
    static void Inner()
    {
        foreach (var frame in new StackTrace(true).GetFrames())
            Console.WriteLine("at {0}.{1}() in {2}:line {3}", frame.GetMethod().DeclaringType.Name,
                frame.GetMethod().Name, Path.GetFileName(frame.GetFileName()), frame.GetFileLineNumber());
    }

    static void Middle()
    {
        Inner();
    }

    static void Outer()
    {
        Middle();
    }

    static void Main()
    {
        Outer();
    }
}
