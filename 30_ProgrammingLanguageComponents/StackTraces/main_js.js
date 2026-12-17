// Rosetta Code: Stack traces - https://rosettacode.org/wiki/Stack_traces
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to print (alert is browser-only) the frames of new Error().stack with each path reduced to its base file name; Bun's own start-up frames after the last call in this file are left out. See ATTRIBUTION.md.
function inner() {
  try {
    throw new Error;
  } catch (e) {
    for (const line of e.stack.split("\n")) {
      if (!/^\s*at /.test(line) || !/main_js\.js/.test(line)) continue;
      console.log(line.replace(/\(.*[\/\\]([^\/\\]+)\)/, "($1)").replace(/at .*[\/\\]/, "at "));
    }
  }
}
function middle() { inner(); }
function outer() { middle(); }
outer();
