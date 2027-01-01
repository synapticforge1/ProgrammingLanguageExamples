// Rosetta Code: Reflection/Get source - https://rosettacode.org/wiki/Reflection/Get_source
// Adapted from the Rosetta Code JavaScript solution (GFDL 1.3), rewritten in TypeScript (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The runtime strips the types before it runs the code, so toString returns the function as JavaScript (no type annotations
// here, so it equals the source text). A built-in has only a stub.
function foo() {
  return "foo called";
}

console.log("User function:");
console.log(foo.toString());
console.log("Built-in function:");
console.log(Math.sqrt.toString());
