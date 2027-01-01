#! dotnet script

using System;
using System.Diagnostics;

static void runner()
{
    for (int i = 1; i <= 100000; i++)
    {
        Console.Write($"{i} ");
    }
    Console.WriteLine();
}

Stopwatch stopwatch = new Stopwatch();
stopwatch.Start();
runner();
stopwatch.Stop();
Console.WriteLine($"{stopwatch.ElapsedMilliseconds} ms");
