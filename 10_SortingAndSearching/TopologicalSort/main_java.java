// Rosetta Code: Topological sort - https://rosettacode.org/wiki/Topological_sort
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import java.util.*;

public class Main {

    static final String S = "std, ieee, des_system_lib, dw01, dw02, dw03, dw04, dw05, "
            + "dw06, dw07, dware, gtech, ramlib, std_cell_lib, synopsys";

    static final int[][] EDGES = {
        {2, 0}, {2, 14}, {2, 13}, {2, 4}, {2, 3}, {2, 12}, {2, 1},
        {3, 1}, {3, 10}, {3, 11},
        {4, 1}, {4, 10},
        {5, 0}, {5, 14}, {5, 10}, {5, 4}, {5, 3}, {5, 1}, {5, 11},
        {6, 1}, {6, 3}, {6, 10}, {6, 11},
        {7, 1}, {7, 10},
        {8, 1}, {8, 10},
        {9, 1}, {9, 10},
        {10, 1},
        {11, 1},
        {12, 0}, {12, 1},
        {13, 1}
    };

    public static void main(String[] args) {
        Graph g = new Graph(S, EDGES);

        System.out.println("Compile order, one dependency level per line:");
        List<Integer> order = g.topoSort();
        // the order is topological, so every dependency already has a level
        int[] level = new int[g.numVertices];
        TreeMap<Integer, List<String>> byLevel = new TreeMap<>();
        for (int v : order) {
            level[v] = 1;
            for (int c = 0; c < g.numVertices; c++)
                if (g.adjacency[v][c]) level[v] = Math.max(level[v], level[c] + 1);
            byLevel.computeIfAbsent(level[v], k -> new ArrayList<>()).add(g.vertices[v]);
        }
        for (Map.Entry<Integer, List<String>> e : byLevel.entrySet()) {
            Collections.sort(e.getValue());
            System.out.println(e.getKey() + ": " + String.join(" ", e.getValue()));
        }

        // now add dw04 to the dependencies of dw01 (edge 3 -> 6)
        int[][] edges2 = Arrays.copyOf(EDGES, EDGES.length + 1);
        edges2[EDGES.length] = new int[]{3, 6};
        System.out.println("\nWith dw04 added to the dependencies of dw01:");
        System.out.println(new Graph(S, edges2).topoSort() != null ? "orderable" : "unorderable: dependency cycle detected");
    }
}

class Graph {
    String[] vertices;
    boolean[][] adjacency;
    int numVertices;

    public Graph(String s, int[][] edges) {
        vertices = s.split(", ");
        numVertices = vertices.length;
        adjacency = new boolean[numVertices][numVertices];

        for (int[] edge : edges)
            adjacency[edge[0]][edge[1]] = true;
    }

    List<Integer> topoSort() {
        List<Integer> result = new ArrayList<>();
        List<Integer> todo = new LinkedList<>();

        for (int i = 0; i < numVertices; i++)
            todo.add(i);

        try {
            outer:
            while (!todo.isEmpty()) {
                for (Integer r : todo) {
                    if (!hasDependency(r, todo)) {
                        todo.remove(r);
                        result.add(r);
                         // no need to worry about concurrent modification
                        continue outer;
                    }
                }
                throw new Exception("Graph has cycles");
            }
        } catch (Exception e) {
            return null;
        }
        return result;
    }

    boolean hasDependency(Integer r, List<Integer> todo) {
        for (Integer c : todo) {
            if (adjacency[r][c])
                return true;
        }
        return false;
    }
}
