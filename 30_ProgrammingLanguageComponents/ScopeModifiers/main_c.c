// Rosetta Code: Scope modifiers - https://rosettacode.org/wiki/Scope_modifiers
// Based on the Rosetta Code C solution (GFDL 1.3), with the Python task's four x lookups added; C has no nested functions, so the outer x is passed by pointer. See ATTRIBUTION.md.
#include <stdio.h>

int a;          // a is global
static int p;   // p is "locale" and can be seen only from this file

float v = 100;  // a global (RC declares it "extern float v" and defines it in a second file)

// a "global" function
int code(int arg)
{
  int myp = arg;  // 1) this can be seen only from inside code
                  // 2) In recursive code this variable will be in a
                  //    different stack frame (like a closure)
  static int myc; // 3) still a variable that can be seen only from
                  //    inside code, but its value will be kept
                  //    among different code calls
                  // 4) In recursive code this variable will be the
                  //    same in every stack frame - a significant scoping difference
  myc += myp;
  return myc;
}

// a "local" function; can be seen only inside this file
static void code2(void)
{
  v = v * 1.02;    // update global v
}

const char *x = "From global scope";

static void scoped_local(void) {
    const char *x = "scope local";   // a block-local x hides the global one
    printf("scoped_local scope gives x = %s\n", x);
}
static void scoped_nonlocal(const char **outer_x) {   // C cannot reach a caller's local: it is passed by pointer
    printf("scoped_nonlocal scope gives x = %s\n", *outer_x);
}
static void scoped_global(void) {
    extern const char *x;            // a block-scope extern names the global x
    printf("scoped_global scope gives x = %s\n", x);
}
static void scoped_notdefinedlocally(const char **outer_x) {   // no enclosing function scope in C: passed by pointer
    printf("scoped_notdefinedlocally scope gives x = %s\n", *outer_x);
}

static void outerfunc(void) {
    const char *x = "From scope at outerfunc";
    scoped_local();
    scoped_nonlocal(&x);
    scoped_global();
    scoped_notdefinedlocally(&x);
}

int main(void) {
    a = code(1) + code(2);   // exercise the RC declarations
    p = a;
    code2();
    outerfunc();
    return 0;
}
