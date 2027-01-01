// Rosetta Code: Walk a directory/Recursively - https://rosettacode.org/wiki/Walk_a_directory/Recursively
// Adapted from the Rosetta Code C solution (GFDL 1.3), updated for the zig/mingw toolchain (no regex.h, err.h or lstat: the pattern is a ".mp3" suffix test, stat replaces lstat), the fixture tree rsc/music, and sorted relative output. See ATTRIBUTION.md.
// Changed (D99): a path too long for its buffer is reported and skipped (strncpy left it without an end, strcpy overflowed the list).
#include <sys/types.h>
#include <sys/stat.h>
#include <dirent.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <errno.h>

enum {
	WALK_OK = 0,
	WALK_BADPATTERN,
	WALK_NAMETOOLONG,
	WALK_BADIO,
};

#define WS_NONE		0
#define WS_RECURSIVE	(1 << 0)
#define WS_DEFAULT	WS_RECURSIVE
#define WS_DOTFILES	(1 << 2)	/* per unix convention, .file is hidden */
#define WS_MATCHDIRS	(1 << 3)	/* if pattern is used on dir names too */

#define MAXFOUND 64
#define MAXNAME 512

static char found[MAXFOUND][MAXNAME];
static int nfound = 0;
static const char *suffix = ".mp3";
static size_t rootlen;

static int matches(const char *name)
{
	size_t n = strlen(name), s = strlen(suffix);
	return n >= s && !strcmp(name + n - s, suffix);
}

int walk_recur(char *dname, int spec)
{
	struct dirent *dent;
	DIR *dir;
	struct stat st;
	char fn[FILENAME_MAX];
	int res = WALK_OK;
	int len = strlen(dname);
	if (len >= FILENAME_MAX - 1)
		return WALK_NAMETOOLONG;

	strcpy(fn, dname);
	fn[len++] = '/';

	if (!(dir = opendir(dname))) {
		fprintf(stderr, "can't open %s\n", dname);
		return WALK_BADIO;
	}

	errno = 0;
	while ((dent = readdir(dir))) {
		if (!(spec & WS_DOTFILES) && dent->d_name[0] == '.')
			continue;
		if (!strcmp(dent->d_name, ".") || !strcmp(dent->d_name, ".."))
			continue;

		if (snprintf(fn + len, FILENAME_MAX - len, "%s", dent->d_name) >= FILENAME_MAX - len) {
			fprintf(stderr, "Name too long: %s\n", fn);
			res = WALK_NAMETOOLONG;
			continue;
		}
		if (stat(fn, &st) == -1) {
			fprintf(stderr, "Can't stat %s\n", fn);
			res = WALK_BADIO;
			continue;
		}

		if (S_ISDIR(st.st_mode)) {
			/* recursively follow dirs */
			if ((spec & WS_RECURSIVE))
				walk_recur(fn, spec);

			if (!(spec & WS_MATCHDIRS)) continue;
		}

		/* pattern match */
		if (matches(fn) && nfound < MAXFOUND) {
			if (strlen(fn + rootlen + 1) < MAXNAME)
				strcpy(found[nfound++], fn + rootlen + 1);
			else
				fprintf(stderr, "Name too long: %s\n", fn);
		}
	}

	if (dir) closedir(dir);
	return res ? res : errno ? WALK_BADIO : WALK_OK;
}

int walk_dir(char *dname, int spec)
{
	rootlen = strlen(dname);
	return walk_recur(dname, spec);
}

static int cmp(const void *a, const void *b)
{
	return strcmp((const char *)a, (const char *)b);
}

int main()
{
	int r = walk_dir("rsc/music", WS_DEFAULT);
	switch(r) {
	case WALK_OK:		break;
	case WALK_BADIO:	fprintf(stderr, "IO error\n"); return 1;
	case WALK_BADPATTERN:	fprintf(stderr, "Bad pattern\n"); return 1;
	case WALK_NAMETOOLONG:	fprintf(stderr, "Filename too long\n"); return 1;
	default:
		fprintf(stderr, "Unknown error?\n"); return 1;
	}
	qsort(found, nfound, MAXNAME, cmp);
	for (int i = 0; i < nfound; i++)
		puts(found[i]);
	return 0;
}
