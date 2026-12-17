// Rosetta Code: Call a function - https://rosettacode.org/wiki/Call_a_function
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Adapted: the RC solution is a set of call forms without definitions; the shared functions are defined here and
// called with them (RC's struct-and-macro trick gives named and optional arguments, va_list the variable arguments).
#include <stdio.h>
#include <stdarg.h>
#include <math.h>

void fun1(void) { printf("No arguments\n"); }

void fun2(int i) { printf("One argument = %d\n", i); }

struct v_args { int i; int j; };
void _fun3(struct v_args a) { printf("One required argument = %d, one optional argument = %d\n", a.i, a.j); }
#define fun3(...) _fun3((struct v_args){__VA_ARGS__})

void fun4(int n, ...) {
    va_list ap;
    va_start(ap, n);
    printf("Variable number of arguments = [");
    for (int k = 0; k < n; k++) printf(k ? ", %d" : "%d", va_arg(ap, int));
    printf("]\n");
    va_end(ap);
}

int fun5(int i) { return i * i; }

int fun6(int i, int (*f)(int)) { return f(i); }

double fun7(int i) { return i / 2.0; }

// C has no closures: partial application is a function that keeps its first argument.
void fun8(const char *x, const char *y) { printf("%s %s\n", x, y); }

int main(void) {
    fun1();                       // no arguments
    fun2(2);                      // fixed number of arguments, one here
    fun3(.i = 3);                 // optional argument, default (zero) used here
    fun4(3, 4, 5, 6);             // variable number of arguments
    fun3(.j = 8, .i = 7);         // named arguments, order unimportant
    int b = 0;
    if (b) fun1(); else fun2(9);  // statement context
    printf("%d\n", 1 + fun6(4, fun5) + 3);  // first class context within an expression
    printf("%d\n", fun5(5));      // obtaining return value
    printf("%d\n", (int)round(2.6));        // built-in function
    fun1();                       // subroutine (void)
    printf("%g\n", fun7(11));     // function returning a double
    fun8("Hello", "world");
    return 0;
}
