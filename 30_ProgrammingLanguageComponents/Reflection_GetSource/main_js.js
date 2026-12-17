// Rosetta Code: Reflection/Get source - https://rosettacode.org/wiki/Reflection/Get_source
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to a runnable program. See ATTRIBUTION.md.
// JavaScript reflection: Function.prototype.toString returns a function's source text; a built-in has only a stub.
function foo() {
  return "foo called";
}

console.log("User function:");
console.log(foo.toString());
console.log("Built-in function:");
console.log(Math.sqrt.toString());
