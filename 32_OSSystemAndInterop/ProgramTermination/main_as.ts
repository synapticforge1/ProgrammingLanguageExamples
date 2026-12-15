// Rosetta Code: Program termination - https://rosettacode.org/wiki/Program_termination
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// WASI has no exit hooks, so the cleanup function is called just before process.exit(0); nothing after the exit runs.
function cleanup(): void {
  console.log("Cleanup: exit handler ran");
}

const problem = true;
console.log("The program is running");
if (problem) {
  console.log("A problem occurred: exiting early with status 0");
  cleanup();
  process.exit(0);
}
console.log("This line won't be printed");
