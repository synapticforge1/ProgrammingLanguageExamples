// Rosetta Code: Send an unknown method call - https://rosettacode.org/wiki/Send_an_unknown_method_call
// Transliterated from main_py.py (Rosetta Code has no C solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C has no reflection: the object's methods are listed in a name table, and the method is looked up by its run-time name.
#include <stdio.h>
#include <string.h>

typedef struct Example { int unused; } Example;

static int example_foo(Example *self, int x) { (void)self; return 42 + x; }

typedef struct { const char *name; int (*fn)(Example *, int); } Method;
static const Method example_methods[] = { { "foo", example_foo } };

int main(void) {
    Example example = {0};
    const char *name = "foo";
    for (size_t i = 0; i < sizeof example_methods / sizeof example_methods[0]; i++)
        if (strcmp(example_methods[i].name, name) == 0)
            printf("%d\n", example_methods[i].fn(&example, 5));
    return 0;
}
