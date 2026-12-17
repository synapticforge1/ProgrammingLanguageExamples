# Rosetta Code: Dijkstra's algorithm - https://rosettacode.org/wiki/Dijkstra's_algorithm
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo has no heapq in its standard library, so the priority queue is replaced by picking the closest unvisited vertex.


struct Edge(Copyable, Movable):
    var start: String
    var end: String
    var cost: Int

    def __init__(out self, start: String, end: String, cost: Int):
        self.start = start
        self.end = end
        self.cost = cost


def index_of(names: List[String], name: String) -> Int:
    for i in range(len(names)):
        if names[i] == name:
            return i
    return -1


def dijkstra(edges: List[Edge], source: String, dest: String) -> List[String]:
    var vertices: List[String] = []
    for e in edges:
        if index_of(vertices, e.start) < 0:
            vertices.append(e.start)
        if index_of(vertices, e.end) < 0:
            vertices.append(e.end)

    var src = index_of(vertices, source)
    var dst = index_of(vertices, dest)
    if src < 0:
        return []

    var n = len(vertices)
    var inf = 1 << 60
    var distances: List[Int] = []
    var previous: List[Int] = []
    var done: List[Bool] = []
    for _ in range(n):
        distances.append(inf)
        previous.append(-1)
        done.append(False)
    distances[src] = 0

    while True:
        var u = -1
        for i in range(n):
            if not done[i] and distances[i] < inf and (u < 0 or distances[i] < distances[u]):
                u = i
        if u < 0 or u == dst:
            break
        done[u] = True
        for e in edges:
            if e.start == vertices[u]:
                var v = index_of(vertices, e.end)
                var alt = distances[u] + e.cost
                if alt < distances[v]:
                    distances[v] = alt
                    previous[v] = u

    # Reconstruct path
    var path: List[String] = []
    var curr = dst
    while curr >= 0:
        path.append(vertices[curr])
        curr = previous[curr]
    path.reverse()
    if len(path) == 0 or path[0] != source:
        return []
    return path^


def main():
    var edges: List[Edge] = []
    edges.append(Edge("a", "b", 7))
    edges.append(Edge("a", "c", 9))
    edges.append(Edge("a", "f", 14))
    edges.append(Edge("b", "c", 10))
    edges.append(Edge("b", "d", 15))
    edges.append(Edge("c", "d", 11))
    edges.append(Edge("c", "f", 2))
    edges.append(Edge("d", "e", 6))
    edges.append(Edge("e", "f", 9))

    var path = dijkstra(edges, "a", "e")
    var out = String("[")
    for i in range(len(path)):
        if i > 0:
            out += ", "
        out += "'" + path[i] + "'"
    out += "]"
    print(out)
