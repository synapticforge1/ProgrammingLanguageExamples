// Rosetta Code: Topological sort - https://rosettacode.org/wiki/Topological_sort
// Based on the Rosetta Code JavaScript solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
const libsText = (extra) =>
  `des_system_lib   std synopsys std_cell_lib des_system_lib dw02 dw01 ramlib ieee
  dw01             ieee dw01 dware gtech ${extra}
  dw02             ieee dw02 dware
  dw03             std synopsys dware dw03 dw02 dw01 ieee gtech
  dw04             dw04 ieee dw01 dware gtech
  dw05             dw05 ieee dware
  dw06             dw06 ieee dware
  dw07             ieee dware
  dware            ieee dware
  gtech            ieee gtech
  ramlib           std ieee
  std_cell_lib     ieee std_cell_lib
  synopsys`;

// Returns { S, level } (the topological order and each item's level), or null when cyclic.
function solve(libs) {
  // A map of the input data, with the keys as the packages, and the values as
  // and array of packages on which it depends.
  const D = libs
    .split('\n')
    .map(e => e.split(' ').filter(e => e != ''))
    .reduce((p, c) =>
      p.set(c[0], c.filter((e, i) => i > 0 && e !== c[0] ? e : null)), new Map());
  [].concat(...D.values()).forEach(e => {
    D.set(e, D.get(e) || [])
  });
  const deps = new Map([...D].map(([k, v]) => [k, [...v]])); // untouched copy of the dependencies

  // The above map rotated so that it represents a DAG of the form
  // Map {
  //    A => [ A, B, C],
  //    B => [C],
  //    C => []
  // }
  // where each key represents a node, and the array contains the edges.
  const G = [...D.keys()].reduce((p, c) =>
    p.set(
      c,
      [...D.keys()].filter(e => D.get(e).includes(c))),
    new Map()
  );

  // An array of leaf nodes; nodes with 0 in degrees.
  const Q = [...D.keys()].filter(e => D.get(e).length == 0);

  // The result array.
  const S = [];
  while (Q.length) {
    const u = Q.pop();
    S.push(u);
    G.get(u).forEach(v => {
      D.set(v, D.get(v).filter(e => e !== u));
      if (D.get(v).length == 0) {
        Q.push(v);
      }
    });
  }
  if (S.length < D.size) return null; // some items could never be ordered

  // S is topological, so every dependency already has a level
  const level = new Map();
  for (const u of S) level.set(u, 1 + Math.max(0, ...deps.get(u).map(d => level.get(d))));
  return { S, level };
}

console.log("Compile order, one dependency level per line:");
const { S, level } = solve(libsText(''));
const byLevel = new Map();
for (const u of S) byLevel.set(level.get(u), [...(byLevel.get(level.get(u)) || []), u]);
for (const l of [...byLevel.keys()].sort((a, b) => a - b))
  console.log(`${l}: ${byLevel.get(l).sort().join(' ')}`);
console.log("\nWith dw04 added to the dependencies of dw01:");
console.log(solve(libsText('dw04')) ? "orderable" : "unorderable: dependency cycle detected");
