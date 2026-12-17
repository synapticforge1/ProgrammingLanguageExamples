// Rosetta Code: Scope modifiers - https://rosettacode.org/wiki/Scope_modifiers
// Adapted from the Rosetta Code JavaScript solution (GFDL 1.3), rewritten in TypeScript (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D17): the file held the Ackermann C code, a placeholder; replaced by this program.
(globalThis as Record<string, unknown>).x = "From global scope"; // a property of the global object

class MyClass {
  #privateVar = "initial"; // instance private variable
  static #staticVar = 0; // a class (rather than instance) private variable
  publicMethod(): string { return this.#privateMethod() + MyClass.#staticVar; }
  #privateMethod(): string { return this.#privateVar; }
}
new MyClass().publicMethod();

function outerfunc() {
  const x = "From scope at outerfunc";

  function scopedLocal() {
    const x = "scope local";
    return "scoped_local scope gives x = " + x;
  }
  console.log(scopedLocal());

  function scopedNonlocal() { return "scoped_nonlocal scope gives x = " + x; }
  console.log(scopedNonlocal());

  function scopedGlobal() { return "scoped_global scope gives x = " + (globalThis as Record<string, unknown>).x; }
  console.log(scopedGlobal());

  function scopedNotdefinedlocally() { return "scoped_notdefinedlocally scope gives x = " + x; }
  console.log(scopedNotdefinedlocally());
}

outerfunc();
