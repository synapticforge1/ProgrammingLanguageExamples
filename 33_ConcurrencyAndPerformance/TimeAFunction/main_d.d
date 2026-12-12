// Rosetta Code: Time a function - https://rosettacode.org/wiki/Time_a_function
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data (the functions of main_py.py; times go to stderr). See ATTRIBUTION.md.
import std.stdio, std.datetime.stopwatch, std.algorithm, std.array, std.conv, std.math, std.range;

enum REPS = 10_000;

long sink;

void nothing() {}

int identity(int x) {
    return x;
}

int[] qsort(int[] l) {
    if (l.length <= 1) return l;
    auto lt = l[1 .. $].filter!(y => y < l[0]).array;
    auto ge = l[1 .. $].filter!(y => y >= l[0]).array;
    return qsort(lt) ~ l[0] ~ qsort(ge);
}

// microseconds per call of func(arg), measured with a StopWatch as in the Rosetta Code solution
double timeIt(void function(int) func, int arg) {
    StopWatch sw;
    sw.start();
    foreach (i; 0 .. REPS) func(arg);
    sw.stop();
    return sw.peek().total!"nsecs" / 1000.0 / REPS;
}

void report(string label, void function(int) func, int arg) {
    stderr.writefln("%s takes %.4f microseconds per call", label, timeIt(func, arg));
}

void actNothing(int arg) { nothing(); }
void actIdentity(int arg) { sink += identity(arg); }
void actPow(int arg) { sink += cast(long) pow(2.0, arg); }
void actQsort(int n) { sink += qsort(iota(n).array).length; }

void main() {
    writeln("nothing() -> none");
    report("nothing()", &actNothing, 0);
    writeln("identity(1) -> ", identity(1));
    report("identity(1)", &actIdentity, 1);
    writeln("pow(2, 30) -> ", cast(long) pow(2.0, 30));
    report("pow(2, 30)", &actPow, 30);
    foreach (n; 0 .. 10) {
        writefln("qsort(range(%d)) -> %s", n, "[" ~ qsort(iota(n).array).map!(to!string).join(", ") ~ "]");
        report("qsort(range(" ~ n.to!string ~ "))", &actQsort, n);
    }
}
