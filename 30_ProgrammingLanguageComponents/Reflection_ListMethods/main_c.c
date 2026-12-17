// Rosetta Code: Reflection/List methods - https://rosettacode.org/wiki/Reflection/List_methods
// Transliterated from main_py.py (Rosetta Code has no C solution; the task is omitted for C). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C has no classes, methods or reflection (D73): a class is a struct plus functions, and the program keeps its own method
// table (name, visibility, function pointer) for MySuperClass and MyClass, then lists it sorted by name.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct { const char *name; const char *visibility; void (*fn)(void); } Method;

static void mySuperClassMethod(void) {}
static void myPublicMethod(void) {}
static void myInternalMethod(void) {}
static void myProtectedMethod(void) {}
static void myPrivateMethod(void) {}

static const Method methods[] = {
    {"mySuperClassMethod", "public", mySuperClassMethod},
    {"myPublicMethod", "public", myPublicMethod},
    {"myInternalMethod", "internal", myInternalMethod},
    {"myProtectedMethod", "protected", myProtectedMethod},
    {"myPrivateMethod", "private", myPrivateMethod},
};

static int by_name(const void *a, const void *b) {
    return strcmp(((const Method *)a)->name, ((const Method *)b)->name);
}

int main(void) {
    size_t n = sizeof methods / sizeof methods[0];
    Method sorted[sizeof methods / sizeof methods[0]];
    memcpy(sorted, methods, sizeof methods);
    qsort(sorted, n, sizeof sorted[0], by_name);
    printf("List of methods declared in MyClass and its superclasses:\n\n");
    for (size_t i = 0; i < n; i++) printf("%s, %s\n", sorted[i].name, sorted[i].visibility);
    return 0;
}
