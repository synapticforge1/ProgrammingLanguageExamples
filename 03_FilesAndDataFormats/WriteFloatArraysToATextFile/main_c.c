// Rosetta Code: Write float arrays to a text file - https://rosettacode.org/wiki/Write_float_arrays_to_a_text_file
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to work in work_c/ (D82); removal retries (Windows can briefly hold a deleted file). See ATTRIBUTION.md.
#define _DEFAULT_SOURCE /* usleep on Linux with -std=c17 */
#include <errno.h>
#include <math.h>
#include <stdio.h>
#ifdef _WIN32
#include <direct.h>
#include <io.h>
#include <windows.h>
#define MKDIR(p) _mkdir(p)
#define RMDIR(p) _rmdir(p)
#define EXISTS(p) (_access(p, 0) == 0)
#define SLEEP_MS(n) Sleep(n)
#else
#include <sys/stat.h>
#include <unistd.h>
#define MKDIR(p) mkdir(p, 0777)
#define RMDIR(p) rmdir(p)
#define EXISTS(p) (access(p, F_OK) == 0)
#define SLEEP_MS(n) usleep((n) * 1000)
#endif

// Windows can briefly hold a deleted file, so removal retries.
static void remove_work(void) {
    for (int i = 0; i < 50; i++) {
        remove("work_c/sqrt.dat");
        RMDIR("work_c");
        if (!EXISTS("work_c")) return;
        SLEEP_MS(20);
    }
}

int main(void) {
    double x[4] = {1, 2, 3, 1e11}, y[4];
    char line[128];
    FILE *filePtr;

    remove_work();
    if (MKDIR("work_c") == -1 && errno != EEXIST) {
        perror("Unable to create work folder");
        return 1;
    }

    filePtr = fopen("work_c/sqrt.dat", "w");
    for (int i = 0; i < 4; i++) {
        y[i] = sqrt(x[i]);
        fprintf(filePtr, "%.3g\t%.5g\n", x[i], y[i]);
    }
    fclose(filePtr);

    // check: read the file back and print it
    filePtr = fopen("work_c/sqrt.dat", "r");
    while (fgets(line, sizeof line, filePtr)) fputs(line, stdout);
    fclose(filePtr);

    remove_work();
    return 0;
}
