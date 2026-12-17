// Rosetta Code: Call a function - https://rosettacode.org/wiki/Call_a_function
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Adapted: the RC solution shows call forms without printing; the shared functions are defined here. D has no
// named arguments, so a struct with default fields stands in; RC's sum(int[] arr...) form gives the variable arguments.
import std.stdio, std.math, std.conv, std.algorithm, std.array;

void fun1() { writeln("No arguments"); }

void fun2(int i) { writeln("One argument = ", i); }

struct F3 { int i; int j = 0; }
void fun3(F3 a) { writeln("One required argument = ", a.i, ", one optional argument = ", a.j); }
void fun3(int i, int j = 0) { fun3(F3(i, j)); }  // optional argument, as in RC's foo3

void fun4(int[] v...) { writeln("Variable number of arguments = [", v.map!(to!string).join(", "), "]"); }

int fun5(int i) { return i * i; }

int fun6(int i, int function(int) f) { return f(i); }

double fun7(int i) { return i / 2.0; }

string delegate(string) fun8(string x) { return (string y) => x ~ " " ~ y; }

void main() {
    fun1();                  // no arguments
    fun2(2);                 // fixed number of arguments, one here
    fun3(3);                 // optional argument, default value used here
    fun4(4, 5, 6);           // variable number of arguments
    fun3(F3(7, 8));         // named fields stand in for named arguments
    bool b = false;
    if (b) fun1; else fun2(9);                   // statement context
    writeln(1 + fun6(4, &fun5) + 3);             // first class context within an expression
    writeln(fun5(5));                            // obtaining return value
    writeln(cast(long) round(2.6));              // built-in function
    fun1();                  // subroutine (void)
    writeln(fun7(11));
    writeln(fun8("Hello")("world"));             // partial application by closure
}
