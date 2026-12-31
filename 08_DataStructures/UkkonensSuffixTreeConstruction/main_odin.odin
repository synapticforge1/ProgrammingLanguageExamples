// Rosetta Code: Ukkonen’s suffix tree construction - https://rosettacode.org/wiki/Ukkonen%E2%80%99s_suffix_tree_construction
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:os"
import "core:strings"
import "core:time"

LEAF :: -2 // an end of LEAF means "the current leaf_end"

max_char := 128
text: string
size: int

// node arrays; node 0 is the root, so a child slot of 0 means "no child"
start_a, end_a, link_a, sidx_a, child: []int
node_count: int

root: int
last_new_node: int
active_node: int
active_edge: int
active_length: int
remaining_suffix_count: int
leaf_end: int
max_height: int
substring_start_index: int

new_node :: proc(start, end: int) -> int {
	n := node_count
	node_count += 1
	start_a[n] = start
	end_a[n] = end
	link_a[n] = root
	sidx_a[n] = -1
	return n
}

edge_length :: proc(n: int) -> int {
	if n == root {
		return 0
	}
	e := leaf_end if end_a[n] == LEAF else end_a[n]
	return e - start_a[n] + 1
}

walk_down :: proc(curr: int) -> bool {
	length := edge_length(curr)
	if active_length >= length {
		active_edge += length
		active_length -= length
		active_node = curr
		return true
	}
	return false
}

extend_suffix_tree :: proc(pos: int) {
	c := int(text[pos])
	leaf_end = pos
	remaining_suffix_count += 1
	last_new_node = -1
	for remaining_suffix_count > 0 {
		if active_length == 0 {
			active_edge = pos
		}
		idx := active_node * max_char + int(text[active_edge])
		if child[idx] == 0 {
			child[idx] = new_node(pos, LEAF)
			if last_new_node != -1 {
				link_a[last_new_node] = active_node
				last_new_node = -1
			}
		} else {
			next := child[idx]
			if walk_down(next) {
				continue
			}
			if int(text[start_a[next] + active_length]) == c {
				if last_new_node != -1 && active_node != root {
					link_a[last_new_node] = active_node
					last_new_node = -1
				}
				active_length += 1
				break
			}
			split := new_node(start_a[next], start_a[next] + active_length - 1)
			child[active_node * max_char + int(text[active_edge])] = split
			child[split * max_char + c] = new_node(pos, LEAF)
			start_a[next] += active_length
			child[split * max_char + int(text[start_a[next]])] = next
			if last_new_node != -1 {
				link_a[last_new_node] = split
			}
			last_new_node = split
		}
		remaining_suffix_count -= 1
		if active_node == root && active_length > 0 {
			active_length -= 1
			active_edge = pos - remaining_suffix_count + 1
		} else if active_node != root {
			active_node = link_a[active_node]
		}
	}
}

set_suffix_index_by_dfs :: proc(n, label_height: int) {
	is_leaf := true
	for i in 0 ..< max_char {
		c := child[n * max_char + i]
		if c != 0 {
			is_leaf = false
			set_suffix_index_by_dfs(c, label_height + edge_length(c))
		}
	}
	if is_leaf {
		sidx_a[n] = size - label_height
	}
}

build_suffix_tree :: proc(s: string, alphabet: int) {
	text = s
	max_char = alphabet
	size = len(s)
	max_nodes := 2 * size + 2
	start_a = make([]int, max_nodes)
	end_a = make([]int, max_nodes)
	link_a = make([]int, max_nodes)
	sidx_a = make([]int, max_nodes)
	child = make([]int, max_nodes * max_char)
	node_count = 0
	root = 0
	root = new_node(-1, -1)
	active_node = root
	active_edge = -1
	active_length = 0
	remaining_suffix_count = 0
	leaf_end = -1
	for i in 0 ..< size {
		extend_suffix_tree(i)
	}
	set_suffix_index_by_dfs(root, 0)
}

free_suffix_tree :: proc() {
	delete(start_a)
	delete(end_a)
	delete(link_a)
	delete(sidx_a)
	delete(child)
}

do_traversal :: proc(n, label_height: int) {
	if sidx_a[n] == -1 {
		for i in 0 ..< max_char {
			c := child[n * max_char + i]
			if c != 0 {
				do_traversal(c, label_height + edge_length(c))
			}
		}
	} else if sidx_a[n] > -1 && max_height < label_height - edge_length(n) {
		max_height = label_height - edge_length(n)
		substring_start_index = sidx_a[n]
	}
}

get_longest_repeated_substring :: proc(label: string) {
	max_height = 0
	substring_start_index = 0
	do_traversal(root, 0)
	shown := text if len(label) == 0 else label
	if max_height == 0 {
		fmt.printfln("  %s is: No repeated substring", shown)
	} else {
		fmt.printfln("  %s is: %s", shown, text[substring_start_index:substring_start_index + max_height])
	}
}

main :: proc() {
	tests := [?]string{"GEEKSFORGEEKS$", "AAAAAAAAAA$", "ABCDEFG$", "ABABABA$", "ATCGATCGA$", "banana$", "abcpqrabpqpq$", "pqrpqpqabab$"}
	fmt.println("Longest Repeated Substring in:\n")
	for t in tests {
		build_suffix_tree(t, 128)
		get_longest_repeated_substring("")
		free_suffix_tree()
	}
	fmt.println()

	data, err := os.read_entire_file_from_path("rsc/piDigits.txt", context.allocator)
	if err != nil {
		fmt.eprintln("cannot read rsc/piDigits.txt")
		os.exit(1)
	}
	pi_str := string(data)
	numbers := [?]int{1000, 10000, 100000}
	for number in numbers {
		start := time.now()
		s := strings.concatenate({pi_str[:number], "$"})
		build_suffix_tree(s, 58)
		label := fmt.aprintf("first %d d.p. of Pi", number)
		get_longest_repeated_substring(label)
		free_suffix_tree()
		delete(label)
		delete(s)
		fmt.eprintfln("  (this took %.0fms)", time.duration_milliseconds(time.since(start)))
	}
	fmt.println("\nTimings are written to stderr.")
}
