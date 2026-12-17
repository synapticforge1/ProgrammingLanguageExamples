// Rosetta Code: Variadic function - https://rosettacode.org/wiki/Variadic_function
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// AssemblyScript has rest parameters only for its own classes, not for plain functions: printAll takes an Array, and the call site builds it.
function printAll(things: Array<string>): void {
  for (let i = 0; i < things.length; i++) {
    console.log(things[i]);
  }
}

printAll(["Mary", "had", "a", "little", "lamb"]);
const args: Array<string> = ["Rosetta", "Code", "Is", "Awesome!"];
printAll(args);
