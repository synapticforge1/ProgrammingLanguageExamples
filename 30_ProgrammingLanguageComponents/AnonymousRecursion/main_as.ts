// Rosetta Code: Anonymous recursion - https://rosettacode.org/wiki/Anonymous_recursion
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// AssemblyScript has no closures or nested functions, so the helper is a module-level function.
function actualFib(n: i32): i64 {
  if (n < 2) {
    return n;
  }
  return actualFib(n - 1) + actualFib(n - 2);
}

function fib(n: i32): i64 {
  return actualFib(n);
}

const ns: Array<i32> = [-1, 0, 1, 2, 3, 4, 5, 10];
for (let i = 0; i < ns.length; i++) {
  const n = ns[i];
  if (n < 0) {
    console.log("Fib(" + n.toString() + ") = None");
  } else {
    console.log("Fib(" + n.toString() + ") = " + fib(n).toString());
  }
}
