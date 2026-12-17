// Rosetta Code: Anonymous recursion - https://rosettacode.org/wiki/Anonymous_recursion
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md. The RC code throws for a negative n; this one catches that and prints None.
function fibo(n) {
  if (n < 0) { throw "Argument cannot be negative"; }

  return (function fib(n) {
    return (n < 2) ? n : fib(n-1) + fib(n-2);
  })(n);
}

for (const n of [-1, 0, 1, 2, 3, 4, 5, 10]) {
  try {
    console.log(`Fib(${n}) = ${fibo(n)}`);
  } catch (e) {
    console.log(`Fib(${n}) = None`);
  }
}
