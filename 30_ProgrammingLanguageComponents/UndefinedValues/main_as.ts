// Rosetta Code: Undefined values - https://rosettacode.org/wiki/Undefined_values
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// AssemblyScript checks nullable types: a Value | null holds null for "undefined" and cannot be read unchecked.
class Value {}
class Str extends Value {
  constructor(public s: string) { super(); }
}
class Int extends Value {
  constructor(public n: i32) { super(); }
}

let name: Value | null = null;

function check(which: string): void {
  if (name === null) {
    console.log("name is undefined at " + which + " check");
  }
}

check("first");
name = new Str("Chocolate");
check("second");
name = null;
check("third");
name = new Int(42);
check("fourth");
console.log("Done");
