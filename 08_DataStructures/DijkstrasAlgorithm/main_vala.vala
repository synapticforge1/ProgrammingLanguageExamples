// Rosetta Code: Dijkstra's algorithm - https://rosettacode.org/wiki/Dijkstra's_algorithm
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Directed graph from the task: a=0 b=1 c=2 d=3 e=4 f=5; each edge is {start, end, cost}.
const int INF = int.MAX;

int[] dijkstra (int[,] edges, int n, int source, int dest) {
    int[] dist = new int[n];
    int[] prev = new int[n];
    bool[] visited = new bool[n];
    for (int i = 0; i < n; i++) {
        dist[i] = INF;
        prev[i] = -1;
    }
    dist[source] = 0;
    while (true) {
        // vertex with the smallest distance that is not yet visited
        int u = -1;
        for (int i = 0; i < n; i++) {
            if (!visited[i] && (u == -1 || dist[i] < dist[u]))
                u = i;
        }
        if (u == -1 || dist[u] == INF || u == dest)
            break;
        visited[u] = true;
        for (int k = 0; k < edges.length[0]; k++) {
            if (edges[k, 0] != u)
                continue;
            int v = edges[k, 1];
            int alt = dist[u] + edges[k, 2];
            if (alt < dist[v]) {
                dist[v] = alt;
                prev[v] = u;
            }
        }
    }
    int[] path = {};
    for (int cur = dest; cur != -1; cur = prev[cur])
        path += cur;
    return path;
}

void main () {
    string[] names = { "a", "b", "c", "d", "e", "f" };
    int[,] edges = {
        { 0, 1, 7 }, { 0, 2, 9 }, { 0, 5, 14 },
        { 1, 2, 10 }, { 1, 3, 15 }, { 2, 3, 11 },
        { 2, 5, 2 }, { 3, 4, 6 }, { 4, 5, 9 }
    };
    int[] path = dijkstra (edges, 6, 0, 4);
    var sb = new StringBuilder ();
    sb.append ("[");
    // the path was collected from the destination back to the source
    for (int i = path.length - 1; i >= 0; i--) {
        sb.append ("'" + names[path[i]] + "'");
        if (i > 0)
            sb.append (", ");
    }
    sb.append ("]");
    print ("%s\n", sb.str);
}
