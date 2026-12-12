// Original benchmark from this collection (not a Rosetta Code task): Looping
// Transliterated from main_c.c.
import core.stdc.stdio : fprintf, stderr;
import core.time : MonoTime;
import std.stdio : writefln;

void main()
{
    auto start = MonoTime.currTime;

    // Pre-allocated buffer; 1,000,000 numbers need 6,888,896 bytes.
    auto output = new char[8000000];
    size_t len = 0;
    char[12] digits;
    foreach (i; 1 .. 1000001)
    {
        int n = i;
        int d = 0;
        while (n > 0)
        {
            digits[d++] = cast(char)('0' + n % 10);
            n /= 10;
        }
        while (d > 0) output[len++] = digits[--d];
        output[len++] = ' ';
    }

    double ms = (MonoTime.currTime - start).total!"usecs" / 1000.0;
    fprintf(stderr, "%f milli-s\n", ms);

    // The string itself is not printed (about 6.9 MB); a summary read back from it is.
    long count = 0;
    foreach (i; 0 .. len)
    {
        if (output[i] == ' ') count++;
    }
    size_t end = len - 1;            // the trailing space
    size_t first = end;
    while (first > 0 && output[first - 1] != ' ') first--;
    writefln("Built a string of %d numbers: %d characters", count, len);
    writefln("Last number: %s", output[first .. end]);
}
