// Rosetta Code: Update a configuration file - https://rosettacode.org/wiki/Update_a_configuration_file
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed from the RC code: strcasecmp is _stricmp on Windows; main copies rsc/config.txt into a fresh work_c/ folder, update() filters it into work_c/config.new
// which replaces work_c/config.txt, then main prints that file and removes work_c/ (D82; retries removal: Windows can briefly hold a deleted file).
#define _DEFAULT_SOURCE /* Note (Linux): with -std=c17, usleep is hidden without this */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <errno.h>
#include <sys/stat.h>
#ifdef _WIN32
#include <direct.h>
#include <windows.h>
#define MKDIR(p) _mkdir(p)
#define RMDIR(p) _rmdir(p)
#define PAUSE() Sleep(20)
#else
#include <unistd.h>
#define MKDIR(p) mkdir(p, 0777)
#define RMDIR(p) rmdir(p)
#define PAUSE() usleep(20000)
#endif

#ifdef _WIN32
#define strcomp(X, Y) _stricmp(X, Y)
#else
#include <strings.h>
#define strcomp(X, Y) strcasecmp(X, Y)
#endif

struct option
{ const char *name, *value; 
  int flag; };

/* TODO: dynamically obtain these */
struct option updlist[] =
{ { "NEEDSPEELING", NULL },
  { "SEEDSREMOVED", "" },
  { "NUMBEROFBANANAS", "1024" },
  { "NUMBEROFSTRAWBERRIES", "62000" },
  { NULL, NULL } };

int output_opt(FILE *to, struct option *opt)
{ if (opt->value == NULL)
    return fprintf(to, "; %s\n", opt->name);
  else if (opt->value[0] == 0)
    return fprintf(to, "%s\n", opt->name);
  else 
    return fprintf(to, "%s %s\n", opt->name, opt->value); }

int update(FILE *from, FILE *to, struct option *updlist) 
{ char line_buf[256], opt_name[128];
  int i;
  for (;;)
  { size_t len, space_span, span_to_hash;
    if (fgets(line_buf, sizeof line_buf, from) == NULL)
      break;
    len = strlen(line_buf);
    space_span = strspn(line_buf, "\t ");
    span_to_hash = strcspn(line_buf, "#");
    if (space_span == span_to_hash)
      goto line_out;
    if (space_span == len)
      goto line_out;
    if ((sscanf(line_buf, "; %127s", opt_name) == 1) ||
        (sscanf(line_buf, "%127s", opt_name) == 1))
    { int flag = 0;
      for (i = 0; updlist[i].name; i++)
      { if (strcomp(updlist[i].name, opt_name) == 0)
        { if (output_opt(to, &updlist[i]) < 0)
            return -1;
          updlist[i].flag = 1;
          flag = 1; } }
      if (flag == 0)
        goto line_out; }
    else
  line_out: 
      if (fprintf(to, "%s", line_buf) < 0)
        return -1;
    continue; }
  { for (i = 0; updlist[i].name; i++)
    { if (!updlist[i].flag)
        if (output_opt(to, &updlist[i]) < 0)
          return -1; } }
  return feof(from) ? 0 : -1; }

static int gone(void)
{ struct stat st;
  return stat("work_c", &st) != 0 && errno == ENOENT; }

/* Remove the work folder, retrying (Windows can briefly hold a deleted file). */
static void remove_work(void)
{ int i;
  for (i = 0; i < 50; i++)
  { remove("work_c/config.txt"); remove("work_c/config.new"); RMDIR("work_c");
    if (gone()) return;
    PAUSE(); }
  remove("work_c/config.txt"); remove("work_c/config.new");
  if (RMDIR("work_c") != 0 && !gone())
  { fprintf(stderr, "cannot remove work_c\n");
    exit(EXIT_FAILURE); } }

int main(void)
{ char buf[256];
  FILE *in, *out;
  remove_work();
  MKDIR("work_c");
  in = fopen("rsc/config.txt", "r");
  out = fopen("work_c/config.txt", "w");
  if (in == NULL || out == NULL)
  { fprintf(stderr, "failed\n");
    return (EXIT_FAILURE); }
  while (fgets(buf, sizeof buf, in) != NULL)
    fputs(buf, out);
  fclose(in);
  fclose(out);
  in = fopen("work_c/config.txt", "r");
  out = fopen("work_c/config.new", "w");
  if (in == NULL || out == NULL || update(in, out, updlist) < 0)
  { fprintf(stderr, "failed\n");
    return (EXIT_FAILURE); }
  fclose(in);
  fclose(out);
  remove("work_c/config.txt");
  rename("work_c/config.new", "work_c/config.txt");
  in = fopen("work_c/config.txt", "r");
  if (in == NULL)
  { fprintf(stderr, "failed\n");
    return (EXIT_FAILURE); }
  while (fgets(buf, sizeof buf, in) != NULL)
    fputs(buf, stdout);
  fclose(in);
  remove_work();
  return 0; }
