// Rosetta Code: Sort three variables - https://rosettacode.org/wiki/Sort_three_variables
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function less(a: string, b: string): bool {
  return a < b;
}

function sortStrings(x: string, y: string, z: string): void {
  console.log("Before: x = " + x + "; y = " + y + "; z = " + z);
  if (less(y, x)) { const t = x; x = y; y = t; }
  if (less(z, y)) { const t = y; y = z; z = t; }
  if (less(y, x)) { const t = x; x = y; y = t; }
  console.log("After:  x = " + x + "; y = " + y + "; z = " + z);
}

function sortInts(x: i32, y: i32, z: i32): void {
  console.log("Before: x = " + x.toString() + "; y = " + y.toString() + "; z = " + z.toString());
  if (x > y) { const t = x; x = y; y = t; }
  if (y > z) { const t = y; y = z; z = t; }
  if (x > y) { const t = x; x = y; y = t; }
  console.log("After:  x = " + x.toString() + "; y = " + y.toString() + "; z = " + z.toString());
}

sortStrings("lions, tigers, and", "bears, oh my!", '(from the "Wizard of OZ")');
sortInts(77444, -12, 0);
