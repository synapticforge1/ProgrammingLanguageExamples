// Rosetta Code: Variadic function - https://rosettacode.org/wiki/Variadic_function
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// C cannot spread a runtime array into "..." arguments, so the runtime list goes to a second function taking a pointer and a count.
#include <stdio.h>
#include <stdarg.h>

void varstrings(int count, ...)   /* the ellipsis indicates variable arguments */
{
    va_list args;
    va_start(args, count);
    while (count--)
        puts(va_arg(args, const char *));
    va_end(args);
}

void liststrings(const char *const *list, int count)
{
    for (int i = 0; i < count; i++)
        puts(list[i]);
}

int main(){
    varstrings(5, "Mary", "had", "a", "little", "lamb");
    const char *args[] = {"Rosetta", "Code", "Is", "Awesome!"};
    liststrings(args, 4);
    return 0;
}
