// Rosetta Code: Y combinator - https://rosettacode.org/wiki/Y_combinator
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared output format. See ATTRIBUTION.md.
var Y = f => (x => x(x))(y => f(x => y(y)(x)));
var fac = Y(f => n => n > 1 ? n * f(n-1) : 1);
var fib = Y(f => n => n > 2 ? f(n-1) + f(n-2) : 1);

const range = Array.from({length: 10}, (_, i) => i + 1);
console.log("Factorial(1..10)   : " + range.map(fac).join("  "));
console.log("Fibonacci(1..10)   : " + range.map(fib).join("  "));
