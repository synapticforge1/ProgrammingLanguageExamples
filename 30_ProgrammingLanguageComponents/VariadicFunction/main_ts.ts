// Rosetta Code: Variadic function - https://rosettacode.org/wiki/Variadic_function
// Transliterated from main_py.py (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed: the old file held C code (the Ackermann placeholder), not TypeScript; replaced (D17).
function printAll(...things: string[]): void {
  for (const x of things) {
    console.log(x);
  }
}

printAll("Mary", "had", "a", "little", "lamb");
const args: string[] = ["Rosetta", "Code", "Is", "Awesome!"];
printAll(...args);
