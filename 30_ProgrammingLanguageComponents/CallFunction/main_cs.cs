// Rosetta Code: Call a function - https://rosettacode.org/wiki/Call_a_function
// Based on the Rosetta Code C sharp solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Adapted: the RC solution is a set of call forms without definitions; the shared functions are defined here and
// called with RC's optional-argument, named-argument and params forms.
using System;
using System.Linq;

static void Fun1() => Console.WriteLine("No arguments");
static void Fun2(int i) => Console.WriteLine($"One argument = {i}");
static void Fun3(int i, int j = 0) => Console.WriteLine($"One required argument = {i}, one optional argument = {j}");
static void Fun4(params int[] v) => Console.WriteLine($"Variable number of arguments = [{string.Join(", ", v)}]");
static int Fun5(int i) => i * i;
static int Fun6(int i, Func<int, int> f) => f(i);
static double Fun7(int i) => i / 2.0;
static Func<string, string> Fun8(string x) => y => x + " " + y;

Fun1();                 // no arguments
Fun2(2);                // fixed number of arguments, one here
Fun3(3);                // optional argument, default value used here
Fun4(4, 5, 6);          // variable number of arguments
Fun3(j: 8, i: 7);       // named arguments, order unimportant
bool b = false;
if (b) Fun1(); else Fun2(9);                 // statement context
Console.WriteLine(1 + Fun6(4, Fun5) + 3);    // first class context within an expression
Console.WriteLine(Fun5(5));                  // obtaining return value
Console.WriteLine(Math.Round(2.6));          // built-in function
Fun1();                 // subroutine (void)
Console.WriteLine(Fun7(11));
Console.WriteLine(Fun8("Hello")("world"));   // partial application by closure
