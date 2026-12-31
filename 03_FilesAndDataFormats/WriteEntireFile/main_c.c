// Rosetta Code: Write entire file - https://rosettacode.org/wiki/Write_entire_file
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed (D82): works in a fresh work_c/ folder and removes it at the end, so the example folder stays unchanged. Retries removal (Windows can briefly hold a deleted file).
/*
 * Write Entire File -- RossetaCode -- ASCII version with BUFFERED files
 */

#define _DEFAULT_SOURCE /* Note (Linux): with -std=c17, usleep is hidden without this */
#define _CRT_SECURE_NO_WARNINGS

#include <assert.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <errno.h>
#ifdef _WIN32
#include <windows.h>
#include <direct.h>
#define SLEEP_MS(n) Sleep(n)
#define MKDIR(d) _mkdir(d)
#define RMDIR(d) _rmdir(d)
#else
#include <sys/stat.h>
#define SLEEP_MS(n) usleep((n) * 1000)
#include <unistd.h>
#define MKDIR(d) mkdir(d, 0777)
#define RMDIR(d) rmdir(d)
#endif

/**
 *  Write entire file at once.
 *
 *  @param fileName file name
 *  @param data     buffer with data
 *  @param size     number of bytes to write
 *
 *  @return Number of bytes have been written.
 */
int writeEntireFile(char* fileName, const void* data, size_t size)
{
    size_t numberBytesWritten = 0; // will be updated

    // Notice: assertions can be turned off by #define NDEBUG
    //
    assert( fileName != NULL ); 
    assert( data != NULL );
    assert( size >  0 );

    // Check for a null pointer or an empty file name.
    //
    // BTW, should we write  if ( ptr != NULL)  or simply  if ( ptr )  ? 
    // Both of these forms are correct. At issue is which is more readable.
    //
    if ( fileName != NULL && *fileName != '\0' )
    {
        // Try to open file in BINARY MODE
        //
        FILE* file = fopen(fileName,"wb");

        if ( file != NULL )
        {
            // Return value from fwrite( data, 1, size, file ) is the number
            // of bytes written. Return value from fwrite( data, size, 1, file )
            // is the number of blocks (either 0 or 1) written.
            //
            // Notice, that write (see io.h) is less capable than fwrite.
            //

            if ( data != NULL )
            {
                numberBytesWritten = fwrite( data, 1, size, file );
            }
            fclose( file );
        }
    }
    return numberBytesWritten; 
}

// Remove the work folder, retrying while the folder still exists (Windows can briefly hold a deleted file).
static void removeWork(void)
{
    for ( int i = 0; i < 50; i++ )
    {
        remove("work_c/filename.txt");
        if ( RMDIR("work_c") == 0 || errno == ENOENT ) return;
        SLEEP_MS(20);
    }
}

int main(void)
{
    const char* oldText = "Old content, longer than the new text.";
    const char* newText = "Sample text.";
    char path[] = "work_c/filename.txt";
    char buf[128];

    removeWork();
    if ( MKDIR("work_c") != 0 && errno != EEXIST )
        return EXIT_FAILURE;

    int ok = 1;
    int n = writeEntireFile(path, oldText, strlen(oldText));
    printf("wrote filename.txt (%d bytes)\n", n);
    ok = ok && n == (int)strlen(oldText);
    n = writeEntireFile(path, newText, strlen(newText));
    printf("overwrote filename.txt (%d bytes)\n", n);
    ok = ok && n == (int)strlen(newText);

    FILE* f = fopen(path, "rb");
    size_t got = f ? fread(buf, 1, sizeof buf - 1, f) : 0;
    if ( f ) fclose(f);
    buf[got] = '\0';
    printf("read back: %s\n", buf);

    removeWork();
    return ok ? EXIT_SUCCESS : EXIT_FAILURE;
}
