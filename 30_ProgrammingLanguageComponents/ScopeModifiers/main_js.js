// Rosetta Code: Scope modifiers - https://rosettacode.org/wiki/Scope_modifiers
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), with the Python task's four x lookups added; the page's `const #privateConst` is not valid JavaScript and is left out. See ATTRIBUTION.md.
class MyClass {
  #privateVar = 'initial'; // instance private variable (undefined if not initialized)
  static #staticVar; // a class (rather than instance) private variable

  publicMethod () { return this.#privateMethod(); } // always MyClass.#privateMethod - no prototype chain
  #privateMethod () { return this.#privateVar; }
}
new MyClass().publicMethod();

globalThis.x = 'From global scope'; // a property of the global object

function outerfunc() {
  const x = 'From scope at outerfunc';

  function scopedLocal() {
    const x = 'scope local';
    return 'scoped_local scope gives x = ' + x;
  }
  console.log(scopedLocal());

  function scopedNonlocal() { return 'scoped_nonlocal scope gives x = ' + x; }
  console.log(scopedNonlocal());

  function scopedGlobal() { return 'scoped_global scope gives x = ' + globalThis.x; }
  console.log(scopedGlobal());

  function scopedNotdefinedlocally() { return 'scoped_notdefinedlocally scope gives x = ' + x; }
  console.log(scopedNotdefinedlocally());
}

outerfunc();
