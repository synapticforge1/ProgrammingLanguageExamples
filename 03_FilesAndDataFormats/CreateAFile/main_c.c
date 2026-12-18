// Rosetta Code: Create a file - https://rosettacode.org/wiki/Create_a_file
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to work in work_c/ and skip the root (D82); removal retries (Windows can briefly hold a deleted file). See ATTRIBUTION.md.
#include <direct.h>
#include <errno.h>
#include <windows.h>
#include <io.h>
#include <stdio.h>
#include <sys/stat.h>

// Windows can briefly hold a deleted file, so removal retries.
static void remove_work(void) {
    for (int i = 0; i < 50; i++) {
        _unlink("work_c/output.txt");
        _rmdir("work_c/docs");
        _rmdir("work_c");
        if (_access("work_c", 0) != 0) return;
        Sleep(20);
    }
}

int main(void) {
    int f;

    remove_work();
    if (_mkdir("work_c") == -1 && errno != EEXIST) {
        perror("Unable to create work folder");
        return 1;
    }

    if (_mkdir("work_c/docs") == -1) {
        perror("Unable to create directory");
    } else {
        printf("docs successfully created\n");
    }

    f = _creat("work_c/output.txt", _S_IWRITE);
    if (f == -1) {
        perror("Unable to create file");
    } else {
        _close(f);
        printf("output.txt successfully created\n");
    }

    printf("Filesystem root skipped (D82): creating files there needs administrator rights\n");
    remove_work();
    return 0;
}
