// Rosetta Code: Synchronous concurrency - https://rosettacode.org/wiki/Synchronous_concurrency
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module synchronous_concurrency;
import std::io;
import std::thread;

// One shared line slot, handed over under a mutex.
Mutex mtx;
ConditionVariable cv;
String line;
bool has_line = false;    // the slot holds a line for the printer
bool done = false;        // the reader has sent every line
bool count_ready = false;
int count = 0;            // number of lines printed

// The printer thread prints every line from the reader and counts them.
fn int printer_entry(void* arg)
{
    mtx.lock()!!;
    while (true)
    {
        while (!has_line && !done) cv.wait(&mtx)!!;
        if (has_line)
        {
            io::printn(line);
            count++;
            has_line = false;
            cv.broadcast();
        }
        else
        {
            break;
        }
    }
    count_ready = true;   // send the count back to the reader
    cv.broadcast();
    mtx.unlock();
    return 0;
}

fn int main()
{
    mtx.init()!!;
    cv.init()!!;
    Thread printer;
    printer.create(&printer_entry, null)!!;

    // The reader (main thread) reads every line of the file and passes it on.
    String text = (String)file::load_temp("rsc/input.txt")!!;
    foreach (l : text.tsplit("\n"))
    {
        if (l.len == 0) continue;
        mtx.lock()!!;
        while (has_line) cv.wait(&mtx)!!;
        line = l;
        has_line = true;
        cv.broadcast();
        mtx.unlock();
    }

    mtx.lock()!!;
    while (has_line) cv.wait(&mtx)!!;
    done = true;
    cv.broadcast();
    while (!count_ready) cv.wait(&mtx)!!;
    int n = count;
    mtx.unlock();

    printer.join()!!;
    io::printfn("Printed %d lines.", n);
    return 0;
}
