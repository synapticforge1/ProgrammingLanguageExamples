// Rosetta Code: Parallel calculations - https://rosettacode.org/wiki/Parallel_calculations
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// One std::thread per number; each thread writes only its own slot of lowest[].
module parallel_calculations;
import std::io, std::thread, std::math;

const int COUNT = 6;

ulong[COUNT] numbers = {
    112272537195293, 112582718962171, 112272537095293,
    115280098190773, 115797840077099, 1099726829285419
};
ulong[COUNT] lowest;

fn ulong lowest_factor(ulong n, ulong start)
{
    if (n % 2 == 0) return 2;
    ulong search_max = (ulong)math::sqrt((double)n) + 1;
    for (ulong i = start; i < search_max; i += 2)
    {
        if (n % i == 0) return i;
    }
    return n;
}

fn int worker(void* arg)
{
    int i = (int)(iptr)arg;
    lowest[i] = lowest_factor(numbers[i], 3);
    return 0;
}

fn void main()
{
    Thread[COUNT] threads;
    for (int i = 0; i < COUNT; i++)
    {
        threads[i].create(&worker, (void*)(iptr)i)!!;
    }
    for (int i = 0; i < COUNT; i++)
    {
        threads[i].join()!!;
    }

    io::printn("For these numbers:");
    foreach (n : numbers) io::printfn("%d", n);

    int best = 0;
    for (int i = 1; i < COUNT; i++)
    {
        if (lowest[i] > lowest[best] || (lowest[i] == lowest[best] && numbers[i] > numbers[best])) best = i;
    }

    ulong n = numbers[best];
    ulong low = lowest[best];
    io::printfn("The one with the largest minimum prime factor is %d:", n);
    io::print("All its prime factors in order are: [");
    bool first = true;
    while (n > 1)
    {
        if (first) { io::printf("%d", low); } else { io::printf(", %d", low); }
        first = false;
        n /= low;
        low = lowest_factor(n, low > 3 ? low : 3);
    }
    io::printn("]");
}
