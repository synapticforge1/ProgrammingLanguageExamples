// Rosetta Code: Stack traces - https://rosettacode.org/wiki/Stack_traces
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). AssemblyScript has no API for the call stack (a trace exists only inside abort messages), so by D73 each function pushes its own name on a stack that inner prints, innermost first. Task text: GFDL 1.3. See ATTRIBUTION.md.
const stack = new Array<string>();

function inner(): void {
  stack.push("inner");
  for (let i = stack.length - 1; i >= 0; i--) console.log("    at " + stack[i] + " (main_as.ts)");
  stack.pop();
}
function middle(): void {
  stack.push("middle");
  inner();
  stack.pop();
}
function outer(): void {
  stack.push("outer");
  middle();
  stack.pop();
}
outer();
