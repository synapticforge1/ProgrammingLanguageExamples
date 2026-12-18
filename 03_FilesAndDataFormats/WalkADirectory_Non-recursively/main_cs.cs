// Rosetta Code: Walk a directory/Non-recursively - https://rosettacode.org/wiki/Walk_a_directory/Non-recursively
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to walk rsc for .mp3 files and print sorted bare names. See ATTRIBUTION.md.
using System;
using System.IO;

namespace DirectoryWalk
{
    class Program
    {
        static void Main(string[] args)
        {
            string[] filePaths = Directory.GetFiles("rsc", "*.mp3");
            Array.Sort(filePaths, StringComparer.Ordinal);
            foreach (string filename in filePaths)
                Console.WriteLine(Path.GetFileName(filename));
        }
    }
}
