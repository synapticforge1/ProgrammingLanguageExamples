// Rosetta Code: Dijkstra's algorithm - https://rosettacode.org/wiki/Dijkstra's_algorithm
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D5): the graph is directed as the task specifies (the reverse edges were removed), and the path prints as a Python-style list.
// Changed (D92): Node's standard library replaces Deno's.
import { strictEqual } from "node:assert";

type Edge = {
  start: string;
  end: string;
  cost: number;
};

class Graph {
  private edges: Edge[];
  private vertices: Set<string>;

  constructor(edges: [string, string, number][]) {
    this.edges = edges.map(([start, end, cost]) => ({ start, end, cost }));
    this.vertices = new Set(
      this.edges.flatMap(({ start, end }) => [start, end])
    );
  }

  dijkstra(source: string, dest: string): string[] {
    strictEqual(this.vertices.has(source), true);

    const dist: Map<string, number> = new Map(
      Array.from(this.vertices).map((vertex) => [vertex, Infinity])
    );
    const previous: Map<string, string | null> = new Map(
      Array.from(this.vertices).map((vertex) => [vertex, null])
    );
    dist.set(source, 0);

    const q = new Set(this.vertices);
    const neighbours: Map<string, Set<[string, number]>> = new Map(
      Array.from(this.vertices).map((vertex) => [vertex, new Set()])
    );

    for (const { start, end, cost } of this.edges) {
      neighbours.get(start)!.add([end, cost]);
    }

    while (q.size > 0) {
      const u = Array.from(q).reduce((a, b) =>
        dist.get(a)! < dist.get(b)! ? a : b
      );
      q.delete(u);

      if (dist.get(u) === Infinity || u === dest) {
        break;
      }

      for (const [v, cost] of neighbours.get(u)!) {
        const alt = dist.get(u)! + cost;
        if (alt < dist.get(v)!) {
          dist.set(v, alt);
          previous.set(v, u);
        }
      }
    }

    const s: string[] = [];
    let u: string | null = dest;
    while (previous.get(u!) !== null) {
      s.unshift(u!);
      u = previous.get(u!)!;
    }
    s.unshift(u!);
    return s;
  }
}

(function main() {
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
})()

