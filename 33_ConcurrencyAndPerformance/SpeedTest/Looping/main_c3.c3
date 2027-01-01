// Original benchmark from this collection (not a Rosetta Code task): Looping
// Transliterated from main_c.c.
import std::io;
import std::time::clock;

fn int main()
{
    Clock start = clock::now();

    // Pre-allocated buffer; 1,000,000 numbers need 6,888,896 bytes.
    char[] output = mem::new_array(char, 8000000);
    usz len = 0;
    char[12] digits;
    for (int i = 1; i <= 1000000; i++)
    {
        int n = i;
        int d = 0;
        while (n > 0)
        {
            digits[d++] = (char)('0' + n % 10);
            n /= 10;
        }
        while (d > 0) output[len++] = digits[--d];
        output[len++] = ' ';
    }

    io::eprintfn("%s milli-s", (double)(start.mark()) * 1000.0 / 1000000.0);

    // The string itself is not printed (about 6.9 MB); a summary read back from it is.
    long count = 0;
    for (usz i = 0; i < len; i++)
    {
        if (output[i] == ' ') count++;
    }
    usz end = len - 1;            // the trailing space
    usz first = end;
    while (first > 0 && output[first - 1] != ' ') first--;
    io::printfn("Built a string of %d numbers: %d characters", count, len);
    io::printfn("Last number: %s", (String)output[first:end - first]);
    mem::free(output);
    return 0;
}
