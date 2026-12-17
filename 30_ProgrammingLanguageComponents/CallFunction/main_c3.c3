// Rosetta Code: Call a function - https://rosettacode.org/wiki/Call_a_function
// Transliterated from main_kt.kt (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C3 has named arguments and default values itself (C3 0.8 calls named arguments as name: value), and a typed
// variadic parameter (int...). It has no closures, so partial application is a struct that keeps the first argument.
import std::io;
import std::math;

fn void fun1() { io::printn("No arguments"); }

fn void fun2(int i) { io::printfn("One argument = %d", i); }

fn void fun3(int i, int j = 0) { io::printfn("One required argument = %d, one optional argument = %d", i, j); }

fn void fun4(int... v)
{
    io::print("Variable number of arguments = [");
    foreach (k, x : v)
    {
        if (k > 0) io::print(", ");
        io::printf("%d", x);
    }
    io::printn("]");
}

fn int fun5(int i) { return i * i; }

alias IntFn = fn int(int);

fn int fun6(int i, IntFn f) { return f(i); }

fn double fun7(int i) { return i / 2.0; }

struct Fun8 { String x; }

fn void Fun8.call(&self, String y) { io::printfn("%s %s", self.x, y); }

fn void main()
{
    fun1();                // no arguments
    fun2(2);               // fixed number of arguments, one here
    fun3(3);               // optional argument, default value used here
    fun4(4, 5, 6);         // variable number of arguments
    fun3(i: 7, j: 8);      // named arguments (C3 requires the declared order)
    bool b = false;
    if (b)
    {
        fun1();
    }
    else
    {
        fun2(9);           // statement context
    }
    io::printfn("%d", 1 + fun6(4, &fun5) + 3);   // first class context within an expression
    io::printfn("%d", fun5(5));                  // obtaining return value
    io::printfn("%d", (int)math::round(2.6));    // built-in function
    fun1();                // subroutine (void)
    io::printfn("%g", fun7(11));
    Fun8 f = { "Hello" };
    f.call("world");       // partial application
}
