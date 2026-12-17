// Rosetta Code: Call an object method - https://rosettacode.org/wiki/Call_an_object_method
// Based on the Rosetta Code C solution (GFDL 1.3) (a struct holding a function pointer), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdio.h>

/* C has no methods: the "method" is a function pointer held in the struct,
   as in the Rosetta Code program (functionPair.funcPtr). */
typedef struct {
    void (*instanceMethod)(const char *s);
} MyClass;

void instanceMethod(const char *s) {
    printf("%s\n", s);
}

/* the "static method" is a plain function */
void MyClass_staticMethod(const char *s) {
    printf("%s\n", s);
}

int main(void) {
    MyClass mc = {.instanceMethod = &instanceMethod};
    mc.instanceMethod("Hello instance world!");
    MyClass_staticMethod("Hello static world!");
    return 0;
}
