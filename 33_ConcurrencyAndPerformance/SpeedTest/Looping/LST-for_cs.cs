using System;
using System.Diagnostics;

class Program
{
    static void Runner()
    {
        for (int i = 1; i <= 100000; i++)
        {
            Console.Write($"{i} ");
        }
        Console.WriteLine();
    }

    static void Main()
    {
        Stopwatch stopwatch = new Stopwatch();
        stopwatch.Start();
        Runner();
        stopwatch.Stop();
        Console.WriteLine($"{stopwatch.ElapsedMilliseconds} ms");
    }
}

Application.run(new Main())

