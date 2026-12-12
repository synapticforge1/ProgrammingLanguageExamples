// Original benchmark from this collection (not a Rosetta Code task): Calc_N
// Transliterated from main_c.c.
module calc_n;
import std::io, std::thread, std::atomic, std::time::clock, std::os;

struct Job
{
    long n;
    long max_a1;
}

Atomic{long} next_a1;
Atomic{long} total_ans;

fn long partial(long n, long a1)
{
    long acc = 0;
    long r1 = n - a1;
    for (long a2 = a1; a2 <= r1 / 7; a2++)
    {
        long r2 = r1 - a2;
        long x2 = a1 ^ a2;
        for (long a3 = a2; a3 <= r2 / 6; a3++)
        {
            long r3 = r2 - a3;
            long x3 = x2 ^ a3;
            for (long a4 = a3; a4 <= r3 / 5; a4++)
            {
                long r4 = r3 - a4;
                long x4 = x3 ^ a4;
                for (long a5 = a4; a5 <= r4 / 4; a5++)
                {
                    long r5 = r4 - a5;
                    long x5 = x4 ^ a5;
                    for (long a6 = a5; a6 <= r5 / 3; a6++)
                    {
                        long r6 = r5 - a6;
                        long x6 = x5 ^ a6;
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

fn int run(void* arg)
{
    Job* job = (Job*)arg;
    long sum = 0;
    while (true)
    {
        long a1 = next_a1.add(1);
        if (a1 > job.max_a1) break;
        sum += partial(job.n, a1);
    }
    total_ans.add(sum);
    return 0;
}

fn void calc_n(long n)
{
    Clock t1 = clock::now();
    Job job = { n, n / 8 };
    next_a1.store(1);
    total_ans.store(0);
    int nt = os::num_cpu();
    if (nt < 1) nt = 1;
    if (nt > 256) nt = 256;
    Thread[256] th;
    for (int i = 0; i < nt; i++) th[i].create(&run, &job)!!;
    for (int i = 0; i < nt; i++) th[i].join()!!;
    io::printfn("n = %d, ans = %d", n, total_ans.load());
    (void)io::stdout().flush();
    io::eprintfn("n = %d, cost = %.6fs", n, (clock::now() - t1).to_sec());
}

fn void main()
{
    long[6] test_values = { 100, 160, 300, 400, 500, 600 };
    foreach (n : test_values) calc_n(n);
}
