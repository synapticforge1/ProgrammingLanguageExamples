// Rosetta Code: Dijkstra's algorithm - https://rosettacode.org/wiki/Dijkstra's_algorithm
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

const int INF = 1000000000;

// Directed graph from the task: a=0 b=1 c=2 d=3 e=4 f=5; each edge is {start, end, cost}.
const int[3][9] EDGES = {
    { 0, 1, 7 }, { 0, 2, 9 }, { 0, 5, 14 },
    { 1, 2, 10 }, { 1, 3, 15 }, { 2, 3, 11 },
    { 2, 5, 2 }, { 3, 4, 6 }, { 4, 5, 9 }
};

// Fills path with the vertices from source to dest and returns their count.
fn int dijkstra(int source, int dest, int[6]* path)
{
    int[6] dist;
    int[6] prev;
    bool[6] visited;
    for (int i = 0; i < 6; i++)
    {
        dist[i] = INF;
        prev[i] = -1;
        visited[i] = false;
    }
    dist[source] = 0;
    while (true)
    {
        // vertex with the smallest distance that is not yet visited
        int u = -1;
        for (int i = 0; i < 6; i++)
        {
            if (!visited[i] && (u == -1 || dist[i] < dist[u])) u = i;
        }
        if (u == -1 || dist[u] == INF || u == dest) break;
        visited[u] = true;
        for (int k = 0; k < 9; k++)
        {
            if (EDGES[k][0] != u) continue;
            int v = EDGES[k][1];
            int alt = dist[u] + EDGES[k][2];
            if (alt < dist[v])
            {
                dist[v] = alt;
                prev[v] = u;
            }
        }
    }
    int[6] rev;
    int n = 0;
    for (int cur = dest; cur != -1; cur = prev[cur])
    {
        rev[n] = cur;
        n++;
    }
    for (int i = 0; i < n; i++) (*path)[i] = rev[n - 1 - i];
    return n;
}

fn void main()
{
    String[6] names = { "a", "b", "c", "d", "e", "f" };
    int[6] path;
    int n = dijkstra(0, 4, &path);
    io::print("[");
    for (int i = 0; i < n; i++)
    {
        if (i > 0) io::print(", ");
        io::printf("'%s'", names[path[i]]);
    }
    io::printn("]");
}
