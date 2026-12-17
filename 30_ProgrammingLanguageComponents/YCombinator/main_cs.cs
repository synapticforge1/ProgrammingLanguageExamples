// Rosetta Code: Y combinator - https://rosettacode.org/wiki/Y_combinator
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared output format. See ATTRIBUTION.md.
using System;
using System.Linq;

using FuncFunc = System.Func<System.Func<int, int>, System.Func<int, int>>;

static class Program {
    struct RecursiveFunc<F> {
        public Func<RecursiveFunc<F>, F> o;
    }

    static Func<A, B> Y<A, B>(Func<Func<A, B>, Func<A, B>> f) {
        var r = new RecursiveFunc<Func<A, B>> {
            o = w => f(x => w.o(w)(x))
        };
        return r.o(r);
    }

    static FuncFunc almost_fac = f => n => n <= 1 ? 1 : n * f(n - 1);

    static FuncFunc almost_fib = f => n => n <= 2 ? 1 : f(n - 1) + f(n - 2);

    static void Main() {
        var fib = Y(almost_fib);
        var fac = Y(almost_fac);
        Console.WriteLine("Factorial(1..10)   : " + string.Join("  ", Enumerable.Range(1, 10).Select(fac)));
        Console.WriteLine("Fibonacci(1..10)   : " + string.Join("  ", Enumerable.Range(1, 10).Select(fib)));
    }
}
