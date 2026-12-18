// Rosetta Code: Read a specific line from a file - https://rosettacode.org/wiki/Read_a_specific_line_from_a_file
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed from the RC code: the file and line are fixed (rsc/input.txt, line 7) and the result is trimmed and worded as the shared output.
using System;
using System.IO;

Console.OutputEncoding = new System.Text.UTF8Encoding(false);
Console.WriteLine(GetLine("rsc/input.txt", 7));

static string GetLine(string path, uint line)
{
    using (var reader = new StreamReader(path))
    {
        try
        {
            for (uint i = 1; i <= line; i++)
            {
                if (reader.EndOfStream)
                    return string.Format("There are only {0} lines in the file", i - 1);

                string text = reader.ReadLine();
                if (i == line)
                {
                    text = text.Trim();
                    return text.Length == 0 ? "The seventh line is empty" : "The seventh line is : " + text;
                }
            }
        }
        catch (IOException ex)
        {
            return ex.Message;
        }
        catch (OutOfMemoryException ex)
        {
            return ex.Message;
        }
    }

    throw new Exception("Something bad happened.");
}
