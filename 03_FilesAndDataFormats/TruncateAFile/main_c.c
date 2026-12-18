// Rosetta Code: Truncate a file - https://rosettacode.org/wiki/Truncate_a_file
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// dotruncate() and oops() are the RC code (Win32); main() now runs the shared scenario instead of reading argv.
#include <windows.h>
#include <direct.h>
#include <stdio.h>
#include <stdlib.h>
#include <wchar.h>

/* Print "message: last Win32 error" to stderr. */
void
oops(const wchar_t *message)
{
	wchar_t *buf;
	DWORD error;

	buf = NULL;
	error = GetLastError();
	FormatMessageW(FORMAT_MESSAGE_ALLOCATE_BUFFER |
	    FORMAT_MESSAGE_FROM_SYSTEM | FORMAT_MESSAGE_IGNORE_INSERTS,
	    NULL, error, 0, (wchar_t *)&buf, 0, NULL);

	if (buf) {
		fwprintf(stderr, L"%ls: %ls", message, buf);
		LocalFree(buf);
	} else {
		/* FormatMessageW failed. */
		fwprintf(stderr, L"%ls: unknown error 0x%x\n",
		    message, error);
	}
}

int
dotruncate(wchar_t *fn, LARGE_INTEGER fp)
{
	HANDLE fh;

	fh = CreateFileW(fn, GENERIC_WRITE, 0, NULL, OPEN_EXISTING, 0, NULL);
	if (fh == INVALID_HANDLE_VALUE) {
		oops(fn);
		return 1;
	}

	if (SetFilePointerEx(fh, fp, NULL, FILE_BEGIN) == 0 ||
	    SetEndOfFile(fh) == 0) {
		oops(fn);
		CloseHandle(fh);
		return 1;
	}

	CloseHandle(fh);
	return 0;
}

static long long
file_size(wchar_t *fn)
{
	WIN32_FILE_ATTRIBUTE_DATA d;
	if (!GetFileAttributesExW(fn, GetFileExInfoStandard, &d))
		return -1;
	return ((long long)d.nFileSizeHigh << 32) | d.nFileSizeLow;
}

/* The task's two error cases, then the RC dotruncate(). */
static void
truncate_file(wchar_t *fn, long long length)
{
	LARGE_INTEGER fp;
	long long size = file_size(fn);

	if (size < 0) {
		printf("File not found\n");
		return;
	}
	if (length >= size) {
		printf("Requested file size isn't less than existing size\n");
		return;
	}
	fp.QuadPart = length;
	if (dotruncate(fn, fp) == 0)
		printf("Truncated test.txt to %lld bytes\n", length);
}

/* retries removal (Windows can briefly hold a deleted file) */
static void
remove_work(void)
{
	int i;

	for (i = 0; i < 50; i++) {
		remove("work_c/test.txt");
		_rmdir("work_c");
		if (GetFileAttributesW(L"work_c") == INVALID_FILE_ATTRIBUTES &&
		    GetLastError() == ERROR_FILE_NOT_FOUND)
			return;
		Sleep(20);
	}
	fprintf(stderr, "cannot remove work_c\n");
	exit(1);
}

int
main(void)
{
	char text[64];
	size_t n;
	FILE *in, *out;
	char buf[256];

	remove_work();
	_mkdir("work_c");
	in = fopen("rsc/test.txt", "rb");
	out = fopen("work_c/test.txt", "wb");
	while ((n = fread(buf, 1, sizeof buf, in)) > 0)
		fwrite(buf, 1, n, out);
	fclose(in);
	fclose(out);

	printf("before: test.txt has %lld bytes\n", file_size(L"work_c/test.txt"));
	truncate_file(L"work_c/test.txt", 10);
	in = fopen("work_c/test.txt", "rb");
	n = fread(text, 1, sizeof text - 1, in);
	text[n] = 0;
	fclose(in);
	printf("after: test.txt has %lld bytes: %s\n", file_size(L"work_c/test.txt"), text);
	truncate_file(L"work_c/test.txt", 10);
	truncate_file(L"work_c/missing.txt", 5);

	remove_work();
	return 0;
}
