// Rosetta Code: Stream merge - https://rosettacode.org/wiki/Stream_merge
// Adapted from the Rosetta Code C solution (GFDL 1.3), generalised from two integer files named on the command line to three word streams (tmpfile()) for the shared test data; the GET/PUT one-item-buffer algorithm is kept. See ATTRIBUTION.md.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define N 3
#define GET(I) { if(fscanf(f[I],"%31s",b[I]) != 1) { fclose(f[I]); f[I] = NULL; } }
#define PUT(I) { printf("%s\n", b[I]); GET(I) }

/* merge the sorted word streams in f[0..n-1] to stdout, one buffered item per stream */
void merge(FILE** f, int n)
{
    char b[N][32];
    int i, best, live;

    for (i = 0; i < n; i++) if (f[i]) GET(i)

    for (;;) {
        best = -1; live = 0;
        for (i = 0; i < n; i++) {
            if (!f[i]) continue;
            live = 1;
            if (best < 0 || strcmp(b[i], b[best]) < 0) best = i;
        }
        if (!live) break;
        PUT(best)
    }
}

static FILE* stream(const char* text)
{
    FILE* t = tmpfile();
    fputs(text, t);
    rewind(t);
    return t;
}

int main(void)
{
    FILE* f[N];
    f[0] = stream("ant cat emu hen");
    f[1] = stream("bee cat dog hen owl");
    f[2] = stream("ape bat dog fox yak");
    merge(f, N);
    return EXIT_SUCCESS;
}
