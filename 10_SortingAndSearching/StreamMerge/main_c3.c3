// Rosetta Code: Stream merge - https://rosettacode.org/wiki/Stream_merge
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// N-stream merge: keep one buffered item per stream, write the smallest, then refill from that stream.
import std::io;

const int N = 3;

// byte-wise string ordering (C3 strings only compare with == and !=)
fn bool less(String a, String b)
{
    usz n = a.len < b.len ? a.len : b.len;
    for (usz k = 0; k < n; k++)
    {
        if (a[k] != b[k]) return a[k] < b[k];
    }
    return a.len < b.len;
}

fn void main()
{
    String[][N] f = {
        { "ant", "cat", "emu", "hen" },
        { "bee", "cat", "dog", "hen", "owl" },
        { "ape", "bat", "dog", "fox", "yak" },
    };
    int[N] pos;
    while (true)
    {
        int best = -1;
        for (int i = 0; i < N; i++)
        {
            if (pos[i] >= f[i].len) continue;
            if (best < 0 || less(f[i][pos[i]], f[best][pos[best]])) best = i;
        }
        if (best < 0) break;
        io::printn(f[best][pos[best]]);
        pos[best]++;
    }
}
