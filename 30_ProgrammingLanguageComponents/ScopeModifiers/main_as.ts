// Rosetta Code: Scope modifiers - https://rosettacode.org/wiki/Scope_modifiers
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). AssemblyScript has no closures over locals, so the outer x is passed in. Task text: GFDL 1.3. See ATTRIBUTION.md.
const x: string = "From global scope";

function scopedLocal(): string {
  const x: string = "scope local"; // shadows the global x
  return "scoped_local scope gives x = " + x;
}
function scopedNonlocal(outerX: string): string {
  return "scoped_nonlocal scope gives x = " + outerX;
}
function scopedGlobal(): string {
  return "scoped_global scope gives x = " + x;
}
function scopedNotdefinedlocally(outerX: string): string {
  return "scoped_notdefinedlocally scope gives x = " + outerX;
}

function outerfunc(): void {
  const x: string = "From scope at outerfunc";
  console.log(scopedLocal());
  console.log(scopedNonlocal(x));
  console.log(scopedGlobal());
  console.log(scopedNotdefinedlocally(x));
}

outerfunc();
