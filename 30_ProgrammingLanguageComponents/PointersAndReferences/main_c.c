// Rosetta Code: Pointers and references - https://rosettacode.org/wiki/Pointers_and_references
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdio.h>
#include <stdlib.h>

typedef struct { int value; } Cell;

static void foo(const char *s) { printf("%s\n", s); }

int main(void) {
    Cell *d = malloc(sizeof *d);
    d->value = 10;
    printf("%d\n", d->value);
    free(d);

    void (*b[1])(const char *);
    b[0] = foo; // a function pointer in an array
    b[0]("foo");

    int var = 3;
    int *pointer = &var;
    int v = *pointer; /* sets v to the value of var (i.e. 3) */
    printf("var = %d, *pointer = %d\n", var, v);
    *pointer = 42; /* sets var to 42 */
    printf("after *pointer = 42: var = %d\n", var);
    int othervar = 7;
    pointer = &othervar;
    printf("pointer rebound to other: *pointer = %d\n", *pointer);

    int array[4] = {1, 2, 3, 7};
    pointer = array;
    v = pointer[3]; /* accesses third-next object, i.e. array[3] */
    printf("element 4 through an array pointer: %d\n", v);

    Cell x = {0};
    Cell *alias = &x;
    x.value = 5;
    printf("alias of an object sees the change: %d\n", alias->value);

    int arr[3] = {1, 2, 3};
    int *same = arr;
    arr[0] = 99;
    int copy[3] = {arr[0], arr[1], arr[2]};
    arr[1] = 77;
    printf("arr = %d %d %d, alias = %d %d %d, copy = %d %d %d\n", arr[0], arr[1], arr[2],
           same[0], same[1], same[2], copy[0], copy[1], copy[2]);

    pointer = NULL; /* needs having stddef.h included */
    printf("pointer is null: %s\n", pointer == NULL ? "true" : "false");
    return 0;
}
