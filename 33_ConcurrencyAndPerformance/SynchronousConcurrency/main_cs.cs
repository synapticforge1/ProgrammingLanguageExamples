// Rosetta Code: Synchronous concurrency - https://rosettacode.org/wiki/Synchronous_concurrency
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
using System;
using System.Threading.Tasks;
using System.Collections.Concurrent;
using System.IO;

BlockingCollection<string?> toWriterTask = new BlockingCollection<string?>();
BlockingCollection<int> fromWriterTask = new BlockingCollection<int>();
Task writer = Task.Factory.StartNew(() => ConsoleWriter(toWriterTask, fromWriterTask), TaskCreationOptions.LongRunning);
Task reader = Task.Factory.StartNew(() => FileReader(fromWriterTask, toWriterTask), TaskCreationOptions.LongRunning);
Task.WaitAll(writer, reader);

static void ConsoleWriter(BlockingCollection<string?> input, BlockingCollection<int> output)
{
    int nLines = 0;
    string? line;
    while ((line = input.Take()) != null)
    {
        Console.WriteLine(line);
        ++nLines;
    }
    output.Add(nLines);
}

static void FileReader(BlockingCollection<int> input, BlockingCollection<string?> output)
{
    StreamReader file = new StreamReader("rsc/input.txt");
    string? line;
    while ((line = file.ReadLine()) != null)
    {
        output.Add(line);
    }
    output.Add(null); // EOF
    Console.WriteLine("Printed " + input.Take() + " lines.");
}
