// Rosetta Code: Truncate a file - https://rosettacode.org/wiki/Truncate_a_file
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data (error messages and a length equal to the file's now count as errors). See ATTRIBUTION.md.
using System;
using System.IO;

namespace TruncateFile
{
    internal class Program
    {
        private static void Main(string[] args)
        {
            RemoveWork();
            Directory.CreateDirectory("work_cs");
            string path = "work_cs/test.txt";
            File.Copy("rsc/test.txt", path);
            Console.WriteLine("before: test.txt has " + new FileInfo(path).Length + " bytes");
            Try(path, 10);
            Console.WriteLine("after: test.txt has " + new FileInfo(path).Length + " bytes: " + File.ReadAllText(path));
            Try(path, 10);
            Try("work_cs/missing.txt", 5);
            RemoveWork();
        }

        // retries removal (Windows can briefly hold a deleted file)
        private static void RemoveWork()
        {
            for (int i = 0; i < 50; i++)
            {
                try { Directory.Delete("work_cs", true); } catch (IOException) { } catch (UnauthorizedAccessException) { }
                if (!Directory.Exists("work_cs")) return;
                System.Threading.Thread.Sleep(20);
            }
            Directory.Delete("work_cs", true);
        }

        private static void Try(string path, long length)
        {
            try
            {
                TruncateFile(path, length);
                Console.WriteLine("Truncated test.txt to " + length + " bytes");
            }
            catch (ArgumentOutOfRangeException)
            {
                Console.WriteLine("Requested file size isn't less than existing size");
            }
            catch (ArgumentException)
            {
                Console.WriteLine("File not found");
            }
        }

        private static void TruncateFile(string path, long length)
        {
            if (!File.Exists(path))
                throw new ArgumentException("No file found at specified path.", "path");

            using (var fileStream = new FileStream(path, FileMode.Open, FileAccess.Write))
            {
                if (fileStream.Length <= length)
                    throw new ArgumentOutOfRangeException("length",
                                                          "The specified length is greater than that of the file.");

                fileStream.SetLength(length);
            }
        }
    }
}
