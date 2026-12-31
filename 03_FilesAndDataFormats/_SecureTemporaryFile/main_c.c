/* Rosetta Code: Secure temporary file - https://rosettacode.org/wiki/Secure_temporary_file */
/* Adapted from the Rosetta Code C solution (GFDL 1.3), updated for the shared output and Windows (no mkstemp there: _mktemp_s and _open with O_EXCL). See ATTRIBUTION.md. */
#define _DEFAULT_SOURCE /* Note (Linux): with -std=c17, mkstemp is hidden without this */
#include <stdlib.h>
#include <stdio.h>
#include <string.h>
#include <fcntl.h>
#include <unistd.h>
#ifdef _WIN32
#include <io.h>
#include <windows.h>
#endif

int main(void)
{
  FILE *fh = tmpfile(); /* file is automatically deleted when program exits */
  /* do stuff with stream "fh" */
  fclose(fh);
  /* The C standard library also has a tmpnam() function to create a file
    for you to open later. But you should not use it because someone else might
    be able to open the file from the time it is created by this function to the
    time you open it. */

  char filename[600];
  int fd;
#ifdef _WIN32
  GetTempPathA(500, filename);
  strcat(filename, "prefixXXXXXX");
  _mktemp_s(filename, strlen(filename) + 1);
  fd = _open(filename, _O_CREAT | _O_EXCL | _O_RDWR | _O_BINARY, 0600);
#else
  strcpy(filename, "/tmp/prefixXXXXXX");
  fd = mkstemp(filename);
#endif
  if (fd < 0) { puts("cannot create a temporary file"); return 1; }
  printf("Temporary file created exclusively - Exists: %s\n", access(filename, 0) == 0 ? "true" : "false");

  const char *text = "Hello, temporary file";
  char buf[64] = {0};
  write(fd, text, strlen(text));
  lseek(fd, 0, SEEK_SET);
  read(fd, buf, sizeof buf - 1);
  printf("Wrote and read back: %s\n", buf);

  close(fd);
  remove(filename);
  printf("Cleanup Check - Exists: %s\n", access(filename, 0) == 0 ? "true" : "false");
  return 0;
}
