// Rosetta Code: Send an unknown method call - https://rosettacode.org/wiki/Send_an_unknown_method_call
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// AssemblyScript has no reflection: the methods are function references in a map keyed by name.
class Example {
  foo(x: i32): i32 {
    return 42 + x;
  }
}

const example = new Example();

function callFoo(x: i32): i32 {
  return example.foo(x);
}

const methods = new Map<string, (x: i32) => i32>();
methods.set("foo", callFoo);

const name = "foo";
if (methods.has(name)) {
  console.log(methods.get(name)(5).toString());
}
