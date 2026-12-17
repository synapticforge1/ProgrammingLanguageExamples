// Rosetta Code: Respond to an unknown method call - https://rosettacode.org/wiki/Respond_to_an_unknown_method_call
// Transliterated from main_py.py (Rosetta Code has no C solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C has no objects or method-missing hook: an "object" is a table of names and function pointers, and call() answers a name not in it.
#include <stdio.h>
#include <string.h>

typedef struct { const char *name; void (*fn)(void); } Method;

static void foo(void) { puts("this is foo"); }
static void bar(void) { puts("this is bar"); }

static const Method example[] = { { "foo", foo }, { "bar", bar } };

static void call(const char *name, int argc, const char **argv) {
    for (size_t i = 0; i < sizeof example / sizeof example[0]; i++) {
        if (strcmp(example[i].name, name) == 0) {
            example[i].fn();
            return;
        }
    }
    printf("tried to handle unknown method %s\n", name);
    if (argc != 0) {
        printf("it had arguments: (");
        for (int i = 0; i < argc; i++) printf("%s'%s'", i ? ", " : "", argv[i]);
        printf("%s)\n", argc == 1 ? "," : "");
    }
}

int main(void) {
    const char *dong[] = { "dong" };
    call("foo", 0, NULL);
    call("bar", 0, NULL);
    call("grill", 0, NULL);
    call("ding", 1, dong);
    return 0;
}
