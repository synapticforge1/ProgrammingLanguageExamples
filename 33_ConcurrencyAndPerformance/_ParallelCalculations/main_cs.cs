// Rosetta Code: Parallel calculations - https://rosettacode.org/wiki/Parallel_calculations
// Written for this collection from the task description (Rosetta Code has no C# solution; the Python version's algorithm, one Task per number). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System;
using System.Linq;
using System.Threading.Tasks;
using System.Collections.Generic;

static ulong LowestFactor(ulong n, ulong start = 3)
{
    if (n % 2 == 0) return 2;
    ulong searchMax = (ulong)Math.Sqrt((double)n) + 1;
    for (ulong i = start; i < searchMax; i += 2)
        if (n % i == 0) return i;
    return n;
}

ulong[] numbers =
{
    112272537195293, 112582718962171, 112272537095293,
    115280098190773, 115797840077099, 1099726829285419
};

// One task per number on the thread pool; Task.WhenAll keeps the input order.
Task<ulong>[] tasks = numbers.Select(n => Task.Run(() => LowestFactor(n))).ToArray();
ulong[] lowest = Task.WhenAll(tasks).GetAwaiter().GetResult();

Console.WriteLine("For these numbers:");
foreach (ulong n in numbers) Console.WriteLine(n);

int best = 0;
for (int i = 1; i < numbers.Length; i++)
    if (lowest[i] > lowest[best] || (lowest[i] == lowest[best] && numbers[i] > numbers[best]))
        best = i;

ulong num = numbers[best], low = lowest[best];
var factors = new List<ulong>();
while (num > 1)
{
    factors.Add(low);
    num /= low;
    low = LowestFactor(num, Math.Max(low, 3UL));
}
Console.WriteLine($"The one with the largest minimum prime factor is {numbers[best]}:");
Console.WriteLine($"All its prime factors in order are: [{string.Join(", ", factors)}]");
