# Rosetta Code: Dijkstra's algorithm - https://rosettacode.org/wiki/Dijkstra's_algorithm
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D5): the graph is directed as the task specifies (the reverse edges were removed).
import heapq
from typing import List, Tuple, Dict, Set

class Graph:
    def __init__(self, edges: List[Tuple[str, str, int]]):
        self.edges = edges
        self.vertices = set()
        for start, end, cost in edges:
            self.vertices.add(start)
            self.vertices.add(end)
            
        # Build adjacency list
        self.neighbors = {v: [] for v in self.vertices}
        for start, end, cost in edges:
            self.neighbors[start].append((end, cost))

    def dijkstra(self, source: str, dest: str) -> List[str]:
        if source not in self.vertices:
            raise ValueError("Source vertex not found")

        distances = {v: float('inf') for v in self.vertices}
        previous = {v: None for v in self.vertices}
        distances[source] = 0
        
        # Priority queue stores (distance, vertex)
        pq = [(0, source)]
        
        while pq:
            current_dist, u = heapq.heappop(pq)

            if u == dest:
                break
            
            if current_dist > distances[u]:
                continue

            for v, cost in self.neighbors[u]:
                alt = distances[u] + cost
                if alt < distances[v]:
                    distances[v] = alt
                    previous[v] = u
                    heapq.heappush(pq, (alt, v))

        # Reconstruct path
        path = []
        curr = dest
        while curr is not None:
            path.insert(0, curr)
            curr = previous[curr]
            
        return path if path[0] == source else []

def main():
    graph = Graph([
        ("a", "b", 7),
        ("a", "c", 9),
        ("a", "f", 14),
        ("b", "c", 10),
        ("b", "d", 15),
        ("c", "d", 11),
        ("c", "f", 2),
        ("d", "e", 6),
        ("e", "f", 9),
    ])

    print(graph.dijkstra("a", "e"))

if __name__ == "__main__":
    main()
