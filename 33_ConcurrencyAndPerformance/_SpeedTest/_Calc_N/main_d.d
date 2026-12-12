// Original benchmark from this collection (not a Rosetta Code task): Calc_N
// Transliterated from main_c.c.
import core.atomic;
import core.thread;
import std.datetime.stopwatch;
import std.parallelism : totalCPUs;
import std.stdio;

long partial(long n, long a1) {
    long acc = 0, r1 = n - a1;
    for (long a2 = a1; a2 <= r1 / 7; a2++) {
        long r2 = r1 - a2, x2 = a1 ^ a2;
        for (long a3 = a2; a3 <= r2 / 6; a3++) {
            long r3 = r2 - a3, x3 = x2 ^ a3;
            for (long a4 = a3; a4 <= r3 / 5; a4++) {
                long r4 = r3 - a4, x4 = x3 ^ a4;
                for (long a5 = a4; a5 <= r4 / 4; a5++) {
                    long r5 = r4 - a5, x5 = x4 ^ a5;
                    for (long a6 = a5; a6 <= r5 / 3; a6++) {
                        long r6 = r5 - a6, x6 = x5 ^ a6;
                        for (long a7 = a6; a7 <= r6 / 2; a7++) {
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

shared long nextA1;
shared long totalAns;

void calcN(long n) {
    auto sw = StopWatch(AutoStart.yes);
    immutable long maxA1 = n / 8;
    atomicStore(nextA1, 1L);
    atomicStore(totalAns, 0L);
    Thread[] pool;
    foreach (i; 0 .. totalCPUs) {
        auto t = new Thread({
            long sum = 0;
            while (true) {
                long a1 = atomicFetchAdd(nextA1, 1L);
                if (a1 > maxA1) break;
                sum += partial(n, a1);
            }
            atomicFetchAdd(totalAns, sum);
        });
        t.start();
        pool ~= t;
    }
    foreach (t; pool) t.join();
    writefln("n = %d, ans = %d", n, atomicLoad(totalAns));
    stdout.flush();
    stderr.writefln("n = %d, cost = %.6fs", n, sw.peek.total!"usecs" / 1e6);
}

void main() {
    foreach (n; [100L, 160, 300, 400, 500, 600]) calcN(n);
}
