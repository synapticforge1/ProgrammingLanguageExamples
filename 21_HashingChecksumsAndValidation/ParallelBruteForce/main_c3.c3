// Rosetta Code: Parallel brute force - https://rosettacode.org/wiki/Parallel_brute_force
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The hash is std::hash::sha256; one thread per first letter.
module parallel_brute_force;
import std::io, std::thread, std::hash::sha256, std::encoding::hex;

String[3] hashes = {
    "1115dd800feaacefdf481f1f9070374a2a81e27880f187396db67958b207cbad",
    "3a7bd3e2360a3d29eea436fcfb7e44c735d117c42d1c1835420b6b9942dd4f1b",
    "74e1bb62f8dabb8125a58852b63bdf6eaef667cb56ac7f7cdba6d7305c50a22f",
};
char[32][3] targets;
// found[i] is the password for hash i; each slot is written by one thread only.
char[5][3] found;
bool[3] have;

fn int worker(void* arg)
{
    char[5] pw = { (char)('a' + (int)(iptr)arg), 'a', 'a', 'a', 'a' };
    for (int b = 'a'; b <= 'z'; b++)
    {
        pw[1] = (char)b;
        for (int c = 'a'; c <= 'z'; c++)
        {
            pw[2] = (char)c;
            for (int d = 'a'; d <= 'z'; d++)
            {
                pw[3] = (char)d;
                for (int e = 'a'; e <= 'z'; e++)
                {
                    pw[4] = (char)e;
                    char[32] digest = sha256::hash(&pw);
                    for (int t = 0; t < 3; t++)
                    {
                        if (digest == targets[t])
                        {
                            found[t] = pw;
                            have[t] = true;
                        }
                    }
                }
            }
        }
    }
    return 0;
}

fn void main()
{
    for (int t = 0; t < 3; t++)
    {
        hex::decode_into(&targets[t], hashes[t])!!;
    }
    Thread[26] threads;
    for (int a = 0; a < 26; a++)
    {
        threads[a].create(&worker, (void*)(iptr)a)!!;
    }
    for (int a = 0; a < 26; a++)
    {
        threads[a].join()!!;
    }
    // Print in the task's hash order, not in the order the threads finish.
    for (int t = 0; t < 3; t++)
    {
        if (have[t]) io::printfn("%s => %s", (String)found[t][:5], hashes[t]);
    }
}
