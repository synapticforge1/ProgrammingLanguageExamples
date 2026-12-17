/* Rosetta Code: Reflection/Get source - https://rosettacode.org/wiki/Reflection/Get_source
   Transliterated from main_go.go (Rosetta Code has no C solution; the task is omitted for C). Task text: GFDL 1.3. See ATTRIBUTION.md.
   C has no reflection (D73), so the program reads its own source file, main_c.c, finds the definition of some_func
   and prints its name, file, line and source text. */
#include <stdio.h>
#include <string.h>

void some_func(void) {
    puts("some_func called");
}

int main(void) {
    FILE *f = fopen("main_c.c", "r");
    if (!f) { puts("cannot read the source file"); return 0; }
    char text[512];
    int n = 0, found = 0;
    while (fgets(text, sizeof text, f)) {
        n++;
        if (!found && strncmp(text, "void some_func(", 15) == 0) {
            found = 1;
            printf("Name of function : some_func\nName of file     : main_c.c\nLine number      : %d\nSource           :\n", n);
        }
        if (found) {
            fputs(text, stdout);
            if (text[0] == '}') break;
        }
    }
    fclose(f);
    return 0;
}
