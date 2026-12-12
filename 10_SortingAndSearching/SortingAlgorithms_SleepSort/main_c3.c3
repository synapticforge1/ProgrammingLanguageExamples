// Rosetta Code: Sorting algorithms/Sleep sort - https://rosettacode.org/wiki/Sorting_algorithms/Sleep_sort
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module sleepsort;
import std::io;
import std::thread;
import std::time;

Mutex out_lock;

// One thread per value: sleep value*50 ms, then print the value.
fn int worker(void* arg)
{
    int c = *(int*)arg;
    thread::sleep_ms((ulong)(c * 50));
    out_lock.lock()!!;
    io::printf("%d ", c);
    io::stdout().flush()!!;
    out_lock.unlock();
    return 0;
}

fn int main()
{
    int[8] v = { 3, 1, 4, 1, 5, 9, 2, 6 };
    Thread[8] t;
    out_lock.init()!!;

    for (int i = 0; i < 8; i++) io::printf("%d%s", v[i], i == 7 ? "\n" : " ");
    io::stdout().flush()!!;
    for (int i = 0; i < 8; i++) t[i].create(&worker, &v[i])!!;
    for (int i = 0; i < 8; i++) t[i].join()!!;
    io::printn();
    return 0;
}
