// Rosetta Code: Walk a directory/Non-recursively - https://rosettacode.org/wiki/Walk_a_directory/Non-recursively
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to walk rsc and print sorted names; the mingw C library has no regex.h, so the .mp3 test is a suffix check. See ATTRIBUTION.md.
#define _DEFAULT_SOURCE /* Note (Linux): with -std=c17, strdup is hidden without this */
#include <sys/types.h>
#include <dirent.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

enum {
    WALK_OK = 0,
    WALK_BADPATTERN,
    WALK_BADOPEN,
};

static int cmpstr(const void *a, const void *b)
{
    return strcmp(*(const char **)a, *(const char **)b);
}

static int ends_with(const char *s, const char *suffix)
{
    size_t n = strlen(s), m = strlen(suffix);
    return n >= m && strcmp(s + n - m, suffix) == 0;
}

int walker(const char *dir, const char *suffix)
{
    struct dirent *entry;
    DIR *d;
    char *names[64];
    int count = 0;

    if (!suffix[0])
        return WALK_BADPATTERN;
    if (!(d = opendir(dir)))
        return WALK_BADOPEN;
    while ((entry = readdir(d)))
        if (ends_with(entry->d_name, suffix) && count < 64)
            names[count++] = strdup(entry->d_name);
    closedir(d);
    qsort(names, count, sizeof(char *), cmpstr);
    for (int i = 0; i < count; i++) {
        puts(names[i]);
        free(names[i]);
    }
    return WALK_OK;
}

int main()
{
    walker("rsc", ".mp3");
    return 0;
}
