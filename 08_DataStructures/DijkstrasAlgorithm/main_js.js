// Rosetta Code: Dijkstra's algorithm - https://rosettacode.org/wiki/Dijkstra's_algorithm
// Transliterated from main_ts.ts (Rosetta Code has no JavaScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Graph {
  constructor(edges) {
    this.edges = edges.map(([start, end, cost]) => ({ start, end, cost }));
    this.vertices = new Set(this.edges.flatMap(({ start, end }) => [start, end]));
  }

  dijkstra(source, dest) {
    if (!this.vertices.has(source)) throw new Error("Source vertex not found");

    const dist = new Map([...this.vertices].map((v) => [v, Infinity]));
    const previous = new Map([...this.vertices].map((v) => [v, null]));
    dist.set(source, 0);

    const q = new Set(this.vertices);
    const neighbours = new Map([...this.vertices].map((v) => [v, []]));
    // The task's graph is directed
    for (const { start, end, cost } of this.edges) {
      neighbours.get(start).push([end, cost]);
    }

    while (q.size > 0) {
      const u = [...q].reduce((a, b) => (dist.get(a) < dist.get(b) ? a : b));
      q.delete(u);

      if (dist.get(u) === Infinity || u === dest) break;

      for (const [v, cost] of neighbours.get(u)) {
        const alt = dist.get(u) + cost;
        if (alt < dist.get(v)) {
          dist.set(v, alt);
          previous.set(v, u);
        }
      }
    }

    const s = [];
    let u = dest;
    while (previous.get(u) !== null) {
      s.unshift(u);
      u = previous.get(u);
    }
    s.unshift(u);
    return s;
  }
}

const graph = new Graph([
  ["a", "b", 7],
  ["a", "c", 9],
  ["a", "f", 14],
  ["b", "c", 10],
  ["b", "d", 15],
  ["c", "d", 11],
  ["c", "f", 2],
  ["d", "e", 6],
  ["e", "f", 9],
]);

console.log("[" + graph.dijkstra("a", "e").map((v) => "'" + v + "'").join(", ") + "]");
