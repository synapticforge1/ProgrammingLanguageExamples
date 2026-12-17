// Rosetta Code: Send an unknown method call - https://rosettacode.org/wiki/Send_an_unknown_method_call
// Adapted from the Rosetta Code JavaScript solution (GFDL 1.3), rewritten in TypeScript (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Example {
  foo(x: number): number {
    return 42 + x;
  }
}

const name = "foo";
const example = new Example() as unknown as Record<string, (x: number) => number>;
console.log(example[name](5)); // 47
