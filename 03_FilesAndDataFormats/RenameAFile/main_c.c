// Rosetta Code: Rename a file - https://rosettacode.org/wiki/Rename_a_file
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed (D82): works in a fresh work_c/ copy of docs/ (removed at the end) so the folder stays unchanged, and skips the filesystem root (needs administrator rights). Windows can briefly lock a just-written directory, so its rename is retried. Removal of the work folder is retried too (Windows can briefly hold a deleted file).
// Changed (D99): a missing file prints a message (it crashed).
#define _DEFAULT_SOURCE /* Note (Linux): with -std=c17, usleep is hidden without this */
#include <stdio.h>
#include <stdlib.h>
#include <sys/stat.h>
#ifdef _WIN32
#include <direct.h>
#include <windows.h>
#define SLEEP_MS(n) Sleep(n)
#define MKDIR(p) _mkdir(p)
#define RMDIR(p) _rmdir(p)
#else
#include <unistd.h>
#define SLEEP_MS(n) usleep((n) * 1000)
#define MKDIR(p) mkdir(p, 0777)
#define RMDIR(p) rmdir(p)
#endif

static int exists(const char *p)
{
  struct stat st;
  return stat(p, &st) == 0;
}

static void cleanup_once(void)
{
  remove("work_c/docs/input.txt");
  remove("work_c/docs/output.txt");
  RMDIR("work_c/docs");
  remove("work_c/mydocs/input.txt");
  remove("work_c/mydocs/output.txt");
  RMDIR("work_c/mydocs");
  RMDIR("work_c");
}

static void cleanup(void)
{
  for (int attempt = 0; attempt < 50; attempt++) {
    cleanup_once();
    if (!exists("work_c"))
      return;
    SLEEP_MS(20);
  }
  exit(1);
}

int main()
{
  cleanup();
  MKDIR("work_c");
  MKDIR("work_c/docs");
  FILE *in = fopen("docs/input.txt", "rb");
  FILE *out = fopen("work_c/docs/input.txt", "wb");
  int c;
  if (in == NULL || out == NULL) {
    fprintf(stderr, "cannot copy docs/input.txt\n");
    if (in) fclose(in);
    if (out) fclose(out);
    cleanup();
    return 1;
  }
  while ((c = fgetc(in)) != EOF)
    fputc(c, out);
  fclose(in);
  fclose(out);

  if (rename("work_c/docs/input.txt", "work_c/docs/output.txt") == 0)
    printf("Renamed docs/input.txt to docs/output.txt\n");
  for (int attempt = 0; attempt < 100; attempt++) {
    if (rename("work_c/docs", "work_c/mydocs") == 0) {
      printf("Renamed docs to mydocs\n");
      break;
    }
    SLEEP_MS(20);
  }
  printf("mydocs/output.txt exists: %s\n", exists("work_c/mydocs/output.txt") ? "true" : "false");
  cleanup();
  printf("Filesystem root: skipped (needs administrator rights)\n");
  return 0;
}
