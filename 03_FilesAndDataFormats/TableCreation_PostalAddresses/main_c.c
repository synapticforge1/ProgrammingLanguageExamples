// Rosetta Code: Table creation/Postal addresses - https://rosettacode.org/wiki/Table_creation/Postal_addresses
// Transliterated from main_py.py (the Rosetta Code C solution creates a SQLite table and is not used here). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in work_c/ (D82); removal retries (Windows can briefly hold a deleted file).
#define _DEFAULT_SOURCE /* usleep on Linux with -std=c17 */
#include <errno.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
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

#define RECORD_LENGTH 127 /* 8 bytes id, 2 bytes text length, 117 bytes text */
#define FILE_NAME "work_c/addresses.dat"

typedef struct {
    uint64_t id;
    const char *name, *street, *city, *state, *zip;
} Address;

// Windows can briefly hold a deleted file, so removal retries.
static void remove_work(void) {
    for (int i = 0; i < 50; i++) {
        remove(FILE_NAME);
        RMDIR("work_c");
        if (!EXISTS("work_c")) return;
        SLEEP_MS(20);
    }
    fprintf(stderr, "cannot remove work_c\n");
    exit(1);
}

// copy s into dst padded with spaces to n characters
static void to_fixed_length(char *dst, const char *s, size_t n) {
    memset(dst, ' ', n);
    size_t len = strlen(s);
    memcpy(dst, s, len < n ? len : n);
}

static void write_record(const Address *a) {
    unsigned char rec[RECORD_LENGTH] = {0};
    for (int i = 0; i < 8; i++) rec[i] = (unsigned char)(a->id >> (56 - 8 * i));
    rec[8] = 0;
    rec[9] = 117;
    char *text = (char *)rec + 10;
    to_fixed_length(text, a->name, 30);
    to_fixed_length(text + 30, a->street, 50);
    to_fixed_length(text + 80, a->city, 25);
    to_fixed_length(text + 105, a->state, 2);
    to_fixed_length(text + 107, a->zip, 10);
    FILE *f = fopen(FILE_NAME, "r+b");
    if (!f) { perror("open"); exit(1); }
    fseek(f, (long)((a->id - 1) * RECORD_LENGTH), SEEK_SET);
    fwrite(rec, 1, RECORD_LENGTH, f);
    fclose(f);
}

// copy a field out of the text, dropping trailing spaces
static void field(char *dst, const char *text, size_t from, size_t n) {
    memcpy(dst, text + from, n);
    dst[n] = 0;
    for (size_t i = n; i > 0 && dst[i - 1] == ' '; i--) dst[i - 1] = 0;
}

static void read_and_print(uint64_t id) {
    unsigned char rec[RECORD_LENGTH];
    FILE *f = fopen(FILE_NAME, "rb");
    if (!f) { perror("open"); exit(1); }
    fseek(f, (long)((id - 1) * RECORD_LENGTH), SEEK_SET);
    if (fread(rec, 1, RECORD_LENGTH, f) != RECORD_LENGTH) { puts("Database is corrupt"); exit(1); }
    fclose(f);
    uint64_t id2 = 0;
    for (int i = 0; i < 8; i++) id2 = (id2 << 8) | rec[i];
    if (id != id2) { puts("Database is corrupt"); exit(1); }
    const char *text = (const char *)rec + 10;
    char name[31], street[51], city[26], state[3], zip[11];
    field(name, text, 0, 30);
    field(street, text, 30, 50);
    field(city, text, 80, 25);
    field(state, text, 105, 2);
    field(zip, text, 107, 10);
    printf("Id       : %llu\nName     : %s\nStreet   : %s\nCity     : %s\nState    : %s\nZip Code : %s\n\n",
           (unsigned long long)id, name, street, city, state, zip);
}

int main(void) {
    Address addresses[2] = {
        {1, "FSF Inc.", "51 Franklin Street", "Boston", "MA", "02110-1301"},
        {2, "The White House", "The Oval Office, 1600 Pennsylvania Avenue NW", "Washington", "DC", "20500"},
    };
    remove_work();
    if (MKDIR("work_c") == -1 && errno != EEXIST) { perror("Unable to create work folder"); return 1; }
    FILE *f = fopen(FILE_NAME, "wb");
    if (!f) { perror("create"); return 1; }
    fclose(f);

    // write the address records to the file
    for (int i = 0; i < 2; i++) write_record(&addresses[i]);

    // now read them back in reverse order and print them out
    for (int i = 2; i >= 1; i--) read_and_print((uint64_t)i);
    remove_work();
    return 0;
}
