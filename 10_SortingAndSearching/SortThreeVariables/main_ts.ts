// Rosetta Code: Sort three variables - https://rosettacode.org/wiki/Sort_three_variables
// Transliterated from main_c.c (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function demo<T extends string | number>(x: T, y: T, z: T): void {
  console.log(`Before: x = ${x}; y = ${y}; z = ${z}`);
  [x, y, z] = [x, y, z].sort((a, b) => (a < b ? -1 : a > b ? 1 : 0));
  console.log(`After:  x = ${x}; y = ${y}; z = ${z}`);
}

demo("lions, tigers, and", "bears, oh my!", '(from the "Wizard of OZ")');
demo(77444, -12, 0);
