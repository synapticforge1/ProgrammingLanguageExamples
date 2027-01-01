// Rosetta Code: Remove lines from a file - https://rosettacode.org/wiki/Remove_lines_from_a_file
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The RC main became remove_lines(file, start, count) (same code); main copies rsc/input_original.txt into a fresh work_c/ folder (D82), prints, removes 3 lines from line 2, prints again and cleans up. Retries removal (Windows can briefly hold a deleted file).
// Changed (D99): a missing file prints a message (it crashed).
#define _DEFAULT_SOURCE /* Note (Linux): with -std=c17, usleep is hidden without this */
#include <stdio.h>
#include <stdlib.h> /* for atoi() and malloc() */
#include <string.h> /* for memmove() */
#include <errno.h>
#ifdef _WIN32
#include <windows.h>
#include <direct.h>
#define SLEEP_MS(n) Sleep(n)
#define MKDIR(p) _mkdir(p)
#define RMDIR(p) _rmdir(p)
#else
#include <sys/stat.h>
#include <unistd.h>
#define SLEEP_MS(n) usleep((n) * 1000)
#define MKDIR(p) mkdir(p, 0777)
#define RMDIR(p) rmdir(p)
#endif

/* Conveniently print to standard error and return nonzero. */
#define ERROR(fmt, arg) return fprintf(stderr, fmt "\n", arg)

static int remove_lines(const char *file, int start, int count)
{
    FILE *fp;
    char *buf;
    size_t sz;
    int lines = 1;
    int dest = 0, src = 0, pos = -1;

    /* Initialization and sanity checks */
    if (count < 1) /* We're a no-op. */
        return 0;

    if (start < 1)
        ERROR("Error: <start> (%d) must be positive", start);

    if ((fp = fopen(file, "r")) == NULL)
        ERROR("No such file: %s", file);

    /* Determine filesize and allocate a buffer accordingly. */
    fseek(fp, 0, SEEK_END);
    sz = ftell(fp);
    buf = malloc(sz + 1);
    rewind(fp);

    /* Fill the buffer, count lines, and remember a few important offsets. */
    /* Note (ARM and RISC-V Linux): plain char is unsigned there, so EOF (-1) stored in a char never compares equal and the
       loop would not end; fgetc's result stays an int. */
    int c;
    while ((c = fgetc(fp)) != EOF) {
        buf[++pos] = (char)c;
        if (c == '\n') {
            ++lines;
            if (lines == start) dest = pos + 1;
            if (lines == start + count) src = pos + 1;
        }
    }
    ++pos; /* the number of characters read */

    /* We've been asked to do something weird; clean up and bail. */
    if (start + count > lines) {
        free(buf);
        fclose(fp);
        ERROR("Error: invalid parameters for file with %d lines", --lines);
    }

    /* Overwrite the lines to be deleted with the survivors. */
    memmove(buf + dest, buf + src, pos - src);

    /* Reopen the file and write back just enough of the buffer. */
    freopen(file, "w", fp);
    fwrite(buf, pos - src + dest, 1, fp);

    free(buf);
    fclose(fp);
    return 0;
}

static void print_file(const char *name, const char *file, const char *message)
{
    char line[256];
    FILE *fp = fopen(file, "r");
    if (fp == NULL) {
        printf("%s does not exist\n", name);
        return;
    }
    printf("\nContents of %s %s:\n", name, message);
    while (fgets(line, sizeof line, fp) != NULL) {
        size_t n = strlen(line);
        while (n > 0 && (line[n - 1] == '\n' || line[n - 1] == '\r' || line[n - 1] == ' '))
            line[--n] = '\0';
        printf("%s\n", line);
    }
    fclose(fp);
}

static int copy_file(const char *from, const char *to)
{
    FILE *in = fopen(from, "rb"), *out = fopen(to, "wb");
    int c;
    if (in == NULL || out == NULL) {
        fprintf(stderr, "cannot copy %s\n", from);
        if (in) fclose(in);
        if (out) fclose(out);
        return 0;
    }
    while ((c = fgetc(in)) != EOF) fputc(c, out);
    fclose(in);
    fclose(out);
    return 1;
}

/* Windows can briefly hold a deleted file: retry the removal up to 50 times, 20 ms apart. */
static void remove_work(void)
{
    for (int i = 0; i < 50; i++) {
        remove("work_c/input.txt");
        if (RMDIR("work_c") == 0 || errno == ENOENT) return;
        SLEEP_MS(20);
    }
    fprintf(stderr, "cannot remove work_c\n");
    exit(1);
}

int main(void)
{
    const char *work = "work_c", *file = "work_c/input.txt";
    remove_work();
    MKDIR(work); /* create if missing */
    if (!copy_file("rsc/input_original.txt", file)) { remove_work(); return 1; }

    print_file("input.txt", file, "before removal");
    remove_lines(file, 2, 3);
    print_file("input.txt", file, "after removal of 3 lines starting from the second");

    remove_work();
    return 0;
}
