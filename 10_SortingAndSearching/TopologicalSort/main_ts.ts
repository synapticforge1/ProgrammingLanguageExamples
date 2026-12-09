// Rosetta Code: Topological sort - https://rosettacode.org/wiki/Topological_sort
// Transliterated from main_c.c (Rosetta Code has no TypeScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
function makeData(dw01Extra = ""): Record<string, string[]> {
  return {
    'des_system_lib': 'std synopsys std_cell_lib des_system_lib dw02 dw01 ramlib ieee'.split(' '),
    'dw01':           ('ieee dw01 dware gtech ' + dw01Extra).trim().split(' '),
    'dw02':           'ieee dw02 dware'.split(' '),
    'dw03':           'std synopsys dware dw03 dw02 dw01 ieee gtech'.split(' '),
    'dw04':           'dw04 ieee dw01 dware gtech'.split(' '),
    'dw05':           'dw05 ieee dware'.split(' '),
    'dw06':           'dw06 ieee dware'.split(' '),
    'dw07':           'ieee dware'.split(' '),
    'dware':          'ieee dware'.split(' '),
    'gtech':          'ieee gtech'.split(' '),
    'ramlib':         'std ieee'.split(' '),
    'std_cell_lib':   'ieee std_cell_lib'.split(' '),
    'synopsys':       [],
  };
}

// Kahn's algorithm, one dependency level at a time (each level sorted alphabetically).
// Returns null when the dependencies cannot be ordered.
function levels(graph: Record<string, string[]>): string[][] | null {
  const deps = new Map<string, Set<string>>();
  for (const [lib, ds] of Object.entries(graph)) {
    if (!deps.has(lib)) deps.set(lib, new Set());
    for (const d of ds) {
      if (d === lib) continue; // ignore self-dependencies
      deps.get(lib)!.add(d);
      if (!deps.has(d)) deps.set(d, new Set());
    }
  }
  const done = new Set<string>();
  const result: string[][] = [];
  while (done.size < deps.size) {
    const ready = [...deps]
      .filter(([k, s]) => !done.has(k) && [...s].every((d) => done.has(d)))
      .map(([k]) => k)
      .sort();
    if (ready.length === 0) return null;
    ready.forEach((r) => done.add(r));
    result.push(ready);
  }
  return result;
}

console.log("Compile order, one dependency level per line:");
levels(makeData())!.forEach((level, i) => console.log(`${i + 1}: ${level.join(" ")}`));
console.log("\nWith dw04 added to the dependencies of dw01:");
console.log(levels(makeData("dw04")) ? "orderable" : "unorderable: dependency cycle detected");
