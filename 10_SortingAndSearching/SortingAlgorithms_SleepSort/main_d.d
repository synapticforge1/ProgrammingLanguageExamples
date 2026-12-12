// Rosetta Code: Sorting algorithms/Sleep sort - https://rosettacode.org/wiki/Sorting_algorithms/Sleep_sort
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated for the shared test data and a pool of one thread per value. See ATTRIBUTION.md.
void main()
{
    import core.thread, std;
    import std.parallelism : TaskPool;

    auto values = [3, 1, 4, 1, 5, 9, 2, 6];
    writeln(values.map!(to!string).join(" "));
    stdout.flush();
    // RC's `parallel` uses one worker per core; a pool with one thread per value sleeps them all at once.
    auto pool = new TaskPool(values.length);
    scope (exit) pool.finish(true);
    foreach (a; pool.parallel(values, 1))
    {
        Thread.sleep(dur!"msecs"(a * 50));
        synchronized { write(a, " "); stdout.flush(); }
    }
    writeln();
}
