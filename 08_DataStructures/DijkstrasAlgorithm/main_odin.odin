// Rosetta Code: Dijkstra's algorithm - https://rosettacode.org/wiki/Dijkstra's_algorithm
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strings"

INF :: max(int)

// Directed graph from the task: a=0 b=1 c=2 d=3 e=4 f=5; each edge is {start, end, cost}.
EDGES := [9][3]int{
	{0, 1, 7}, {0, 2, 9}, {0, 5, 14},
	{1, 2, 10}, {1, 3, 15}, {2, 3, 11},
	{2, 5, 2}, {3, 4, 6}, {4, 5, 9},
}

dijkstra :: proc(source, dest: int) -> [dynamic]int {
	dist: [6]int
	prev: [6]int
	visited: [6]bool
	for i in 0 ..< 6 {
		dist[i] = INF
		prev[i] = -1
	}
	dist[source] = 0
	for {
		// vertex with the smallest distance that is not yet visited
		u := -1
		for i in 0 ..< 6 {
			if !visited[i] && (u == -1 || dist[i] < dist[u]) {
				u = i
			}
		}
		if u == -1 || dist[u] == INF || u == dest {
			break
		}
		visited[u] = true
		for e in EDGES {
			if e[0] != u {
				continue
			}
			alt := dist[u] + e[2]
			if alt < dist[e[1]] {
				dist[e[1]] = alt
				prev[e[1]] = u
			}
		}
	}
	path: [dynamic]int
	for cur := dest; cur != -1; cur = prev[cur] {
		inject_at(&path, 0, cur)
	}
	return path
}

main :: proc() {
	names := [6]string{"a", "b", "c", "d", "e", "f"}
	path := dijkstra(0, 4)
	defer delete(path)
	sb: strings.Builder
	defer strings.builder_destroy(&sb)
	strings.write_string(&sb, "[")
	for v, i in path {
		if i > 0 {
			strings.write_string(&sb, ", ")
		}
		fmt.sbprintf(&sb, "'%s'", names[v])
	}
	strings.write_string(&sb, "]")
	fmt.println(strings.to_string(sb))
}
