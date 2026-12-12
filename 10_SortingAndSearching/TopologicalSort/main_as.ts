// Rosetta Code: Topological sort - https://rosettacode.org/wiki/Topological_sort
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function makeLines(dw01Extra: string): Array<string> {
  return [
    'des_system_lib std synopsys std_cell_lib des_system_lib dw02 dw01 ramlib ieee',
    'dw01 ieee dw01 dware gtech ' + dw01Extra,
    'dw02 ieee dw02 dware',
    'dw03 std synopsys dware dw03 dw02 dw01 ieee gtech',
    'dw04 dw04 ieee dw01 dware gtech',
    'dw05 dw05 ieee dware',
    'dw06 dw06 ieee dware',
    'dw07 ieee dware',
    'dware ieee dware',
    'gtech ieee gtech',
    'ramlib std ieee',
    'std_cell_lib ieee std_cell_lib',
    'synopsys',
  ];
}

function cmp(a: string, b: string): i32 {
  return a < b ? -1 : (a > b ? 1 : 0);
}

// Kahn's algorithm, one dependency level at a time (each level sorted alphabetically).
// Returns null when the dependencies cannot be ordered.
function levels(lines: Array<string>): Array<Array<string>> | null {
  const names = new Array<string>();
  const deps = new Array<Array<string>>();
  for (let i = 0; i < lines.length; i++) {
    const words = lines[i].split(' ').filter((w: string): bool => w.length > 0);
    names.push(words[0]);
    const ds = new Array<string>();
    for (let j = 1; j < words.length; j++) {
      if (words[j] != words[0]) ds.push(words[j]);
    }
    deps.push(ds);
  }
  // a dependency that has no line of its own is a goal without dependencies
  for (let i = 0; i < lines.length; i++) {
    for (let j = 0; j < deps[i].length; j++) {
      if (names.indexOf(deps[i][j]) < 0) {
        names.push(deps[i][j]);
        deps.push(new Array<string>());
      }
    }
  }
  const done = new Array<bool>(names.length).fill(false);
  const result = new Array<Array<string>>();
  let count = 0;
  while (count < names.length) {
    const ready = new Array<string>();
    for (let i = 0; i < names.length; i++) {
      if (done[i]) continue;
      let ok = true;
      for (let j = 0; j < deps[i].length; j++) {
        const k = names.indexOf(deps[i][j]);
        if (k < 0 || !done[k]) { ok = false; break; }
      }
      if (ok) ready.push(names[i]);
    }
    if (ready.length == 0) return null;
    ready.sort(cmp);
    for (let i = 0; i < ready.length; i++) done[names.indexOf(ready[i])] = true;
    count += ready.length;
    result.push(ready);
  }
  return result;
}

console.log("Compile order, one dependency level per line:");
const order = levels(makeLines(""))!;
for (let i = 0; i < order.length; i++) console.log((i + 1).toString() + ": " + order[i].join(" "));
console.log("\nWith dw04 added to the dependencies of dw01:");
console.log(levels(makeLines("dw04")) != null ? "orderable" : "unorderable: dependency cycle detected");
