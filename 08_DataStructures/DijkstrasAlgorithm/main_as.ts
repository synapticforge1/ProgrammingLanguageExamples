// Rosetta Code: Dijkstra's algorithm - https://rosettacode.org/wiki/Dijkstra's_algorithm
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Directed graph from the task: a=0 b=1 c=2 d=3 e=4 f=5; each edge is start, end, cost.
const INF: i32 = i32.MAX_VALUE;
const EDGES: StaticArray<i32> = [
  0, 1, 7, 0, 2, 9, 0, 5, 14,
  1, 2, 10, 1, 3, 15, 2, 3, 11,
  2, 5, 2, 3, 4, 6, 4, 5, 9,
];
const NAMES: StaticArray<string> = ["a", "b", "c", "d", "e", "f"];

function dijkstra(source: i32, dest: i32): Array<i32> {
  const n: i32 = 6;
  const dist = new Array<i32>(n).fill(INF);
  const previous = new Array<i32>(n).fill(-1);
  const q = new Array<bool>(n).fill(true);
  dist[source] = 0;
  while (true) {
    // vertex of q with the smallest distance
    let u: i32 = -1;
    for (let i: i32 = 0; i < n; i++) {
      if (q[i] && (u == -1 || dist[i] < dist[u])) u = i;
    }
    if (u == -1) break;
    q[u] = false;
    if (dist[u] == INF || u == dest) break;
    for (let k: i32 = 0; k < EDGES.length; k += 3) {
      if (EDGES[k] != u) continue;
      const v = EDGES[k + 1];
      const alt = dist[u] + EDGES[k + 2];
      if (alt < dist[v]) {
        dist[v] = alt;
        previous[v] = u;
      }
    }
  }
  const path = new Array<i32>();
  let cur = dest;
  while (cur != -1) {
    path.unshift(cur);
    cur = previous[cur];
  }
  return path;
}

const path = dijkstra(0, 4);
let line = "[";
for (let i = 0; i < path.length; i++) {
  if (i > 0) line += ", ";
  line += "'" + NAMES[path[i]] + "'";
}
console.log(line + "]");
