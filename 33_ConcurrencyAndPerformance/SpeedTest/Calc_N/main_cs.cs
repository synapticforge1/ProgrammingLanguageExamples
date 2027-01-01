// Original benchmark from this collection (not a Rosetta Code task): Calc_N
// Transliterated from main_rs.rs.
// Note (.NET 10): a single C# file is built as a debug program, so a speed test has to ask for optimized code.
#:property Optimize=true
using System;
using System.Diagnostics;
using System.Threading;

static long Partial(long n, long a1)
{
    long acc = 0, r1 = n - a1;
    for (long a2 = a1; a2 <= r1 / 7; a2++)
    {
        long r2 = r1 - a2, x2 = a1 ^ a2;
        for (long a3 = a2; a3 <= r2 / 6; a3++)
        {
            long r3 = r2 - a3, x3 = x2 ^ a3;
            for (long a4 = a3; a4 <= r3 / 5; a4++)
            {
                long r4 = r3 - a4, x4 = x3 ^ a4;
                for (long a5 = a4; a5 <= r4 / 4; a5++)
                {
                    long r5 = r4 - a5, x5 = x4 ^ a5;
                    for (long a6 = a5; a6 <= r5 / 3; a6++)
                    {
                        long r6 = r5 - a6, x6 = x5 ^ a6;
                        for (long a7 = a6; a7 <= r6 / 2; a7++)
                        {
                            long a8 = r6 - a7;
                            acc += x6 ^ a7 ^ a8;
                        }
                    }
                }
            }
        }
    }
    return acc;
}

static void CalcN(long n)
{
    var sw = Stopwatch.StartNew();
    long maxA1 = n / 8, next = 0, total = 0;
    var pool = new Thread[Environment.ProcessorCount];
    for (int i = 0; i < pool.Length; i++)
    {
        pool[i] = new Thread(() =>
        {
            long sum = 0;
            while (true)
            {
                long a1 = Interlocked.Increment(ref next);
                if (a1 > maxA1) break;
                sum += Partial(n, a1);
            }
            Interlocked.Add(ref total, sum);
        });
        pool[i].Start();
    }
    foreach (var t in pool) t.Join();
    Console.WriteLine($"n = {n}, ans = {total}");
    Console.Error.WriteLine($"n = {n}, cost = {sw.Elapsed.TotalSeconds:F6}s");
}

foreach (long n in new long[] { 100, 160, 300, 400, 500, 600 }) CalcN(n);
