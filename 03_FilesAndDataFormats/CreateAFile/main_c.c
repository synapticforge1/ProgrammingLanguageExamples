// Rosetta Code: Create a file - https://rosettacode.org/wiki/Create_a_file
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to work in work_c/ and skip the root (D82); removal retries (Windows can briefly hold a deleted file). See ATTRIBUTION.md.
#define _DEFAULT_SOURCE /* usleep on Linux with -std=c17 */
#include <errno.h>
#include <stdio.h>
#include <fcntl.h>
#include <sys/stat.h>
#ifdef _WIN32
#include <direct.h>
#include <io.h>
#include <windows.h>
#define MKDIR(p) _mkdir(p)
#define RMDIR(p) _rmdir(p)
#define EXISTS(p) (_access(p, 0) == 0)
#define SLEEP_MS(n) Sleep(n)
#else
#include <unistd.h>
#define MKDIR(p) mkdir(p, 0777)
#define RMDIR(p) rmdir(p)
#define EXISTS(p) (access(p, F_OK) == 0)
#define SLEEP_MS(n) usleep((n) * 1000)
#endif

// Windows can briefly hold a deleted file, so removal retries.
static void remove_work(void) {
    for (int i = 0; i < 50; i++) {
        remove("work_c/output.txt");
        RMDIR("work_c/docs");
        RMDIR("work_c");
        if (!EXISTS("work_c")) return;
        SLEEP_MS(20);
    }
}

int main(void) {
    int f;

    remove_work();
    if (MKDIR("work_c") == -1 && errno != EEXIST) {
        perror("Unable to create work folder");
        return 1;
    }

    if (MKDIR("work_c/docs") == -1) {
        perror("Unable to create directory");
    } else {
        printf("docs successfully created\n");
    }

    f = creat("work_c/output.txt", S_IRUSR | S_IWUSR);
    if (f == -1) {
        perror("Unable to create file");
    } else {
        close(f);
        printf("output.txt successfully created\n");
    }

    printf("Filesystem root skipped (D82): creating files there needs administrator rights\n");
    remove_work();
    return 0;
}
