// Rosetta Code: Ukkonen’s suffix tree construction - https://rosettacode.org/wiki/Ukkonen%E2%80%99s_suffix_tree_construction
// Transliterated from main_go.go (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import os
import time

const leaf = -2 // an end of leaf means "the current leaf_end"

// Node arrays; node 0 is the root, so a child slot of 0 means "no child".
struct Tree {
mut:
	max_char                 int
	text                     string
	size                     int
	start_a                  []int
	end_a                    []int
	link_a                   []int
	sidx_a                   []int
	child                    []int
	node_count               int
	root                     int
	last_new_node            int
	active_node              int
	active_edge              int
	active_length            int
	remaining_suffix_count   int
	leaf_end                 int
	max_height               int
	substring_start_index    int
}

fn (mut t Tree) new_node(start int, end int) int {
	n := t.node_count
	t.node_count++
	t.start_a[n] = start
	t.end_a[n] = end
	t.link_a[n] = t.root
	t.sidx_a[n] = -1
	return n
}

fn (t &Tree) edge_length(n int) int {
	if n == t.root {
		return 0
	}
	e := if t.end_a[n] == leaf { t.leaf_end } else { t.end_a[n] }
	return e - t.start_a[n] + 1
}

fn (mut t Tree) walk_down(curr int) bool {
	len := t.edge_length(curr)
	if t.active_length >= len {
		t.active_edge += len
		t.active_length -= len
		t.active_node = curr
		return true
	}
	return false
}

fn (mut t Tree) extend_suffix_tree(pos int) {
	c := int(t.text[pos])
	t.leaf_end = pos
	t.remaining_suffix_count++
	t.last_new_node = -1
	for t.remaining_suffix_count > 0 {
		if t.active_length == 0 {
			t.active_edge = pos
		}
		idx := t.active_node * t.max_char + int(t.text[t.active_edge])
		if t.child[idx] == 0 {
			t.child[idx] = t.new_node(pos, leaf)
			if t.last_new_node != -1 {
				t.link_a[t.last_new_node] = t.active_node
				t.last_new_node = -1
			}
		} else {
			next := t.child[idx]
			if t.walk_down(next) {
				continue
			}
			if int(t.text[t.start_a[next] + t.active_length]) == c {
				if t.last_new_node != -1 && t.active_node != t.root {
					t.link_a[t.last_new_node] = t.active_node
					t.last_new_node = -1
				}
				t.active_length++
				break
			}
			split := t.new_node(t.start_a[next], t.start_a[next] + t.active_length - 1)
			t.child[t.active_node * t.max_char + int(t.text[t.active_edge])] = split
			leaf_node := t.new_node(pos, leaf)
			t.child[split * t.max_char + c] = leaf_node
			t.start_a[next] += t.active_length
			t.child[split * t.max_char + int(t.text[t.start_a[next]])] = next
			if t.last_new_node != -1 {
				t.link_a[t.last_new_node] = split
			}
			t.last_new_node = split
		}
		t.remaining_suffix_count--
		if t.active_node == t.root && t.active_length > 0 {
			t.active_length--
			t.active_edge = pos - t.remaining_suffix_count + 1
		} else if t.active_node != t.root {
			t.active_node = t.link_a[t.active_node]
		}
	}
}

fn (mut t Tree) set_suffix_index_by_dfs(n int, label_height int) {
	mut is_leaf := true
	for i in 0 .. t.max_char {
		c := t.child[n * t.max_char + i]
		if c != 0 {
			is_leaf = false
			t.set_suffix_index_by_dfs(c, label_height + t.edge_length(c))
		}
	}
	if is_leaf {
		t.sidx_a[n] = t.size - label_height
	}
}

fn build_suffix_tree(s string, alphabet int) Tree {
	max_nodes := 2 * s.len + 2
	mut t := Tree{
		max_char: alphabet
		text: s
		size: s.len
		start_a: []int{len: max_nodes}
		end_a: []int{len: max_nodes}
		link_a: []int{len: max_nodes}
		sidx_a: []int{len: max_nodes}
		child: []int{len: max_nodes * alphabet}
		last_new_node: -1
		active_edge: -1
		leaf_end: -1
	}
	t.root = t.new_node(-1, -1)
	t.active_node = t.root
	for i in 0 .. t.size {
		t.extend_suffix_tree(i)
	}
	t.set_suffix_index_by_dfs(t.root, 0)
	return t
}

fn (mut t Tree) do_traversal(n int, label_height int) {
	if t.sidx_a[n] == -1 {
		for i in 0 .. t.max_char {
			c := t.child[n * t.max_char + i]
			if c != 0 {
				t.do_traversal(c, label_height + t.edge_length(c))
			}
		}
	} else if t.sidx_a[n] > -1 && t.max_height < label_height - t.edge_length(n) {
		t.max_height = label_height - t.edge_length(n)
		t.substring_start_index = t.sidx_a[n]
	}
}

fn (mut t Tree) get_longest_repeated_substring(label string) {
	t.max_height = 0
	t.substring_start_index = 0
	t.do_traversal(t.root, 0)
	shown := if label.len == 0 { t.text } else { label }
	if t.max_height == 0 {
		println('  ${shown} is: No repeated substring')
	} else {
		println('  ${shown} is: ${t.text[t.substring_start_index..t.substring_start_index + t.max_height]}')
	}
}

fn main() {
	tests := ['GEEKSFORGEEKS$', 'AAAAAAAAAA$', 'ABCDEFG$', 'ABABABA$', 'ATCGATCGA$', 'banana$', 'abcpqrabpqpq$',
		'pqrpqpqabab$']
	println('Longest Repeated Substring in:\n')
	for test in tests {
		mut t := build_suffix_tree(test, 128)
		t.get_longest_repeated_substring('')
	}
	println('')

	pi_str := os.read_file('rsc/piDigits.txt') or { panic(err) }.trim_space()
	for number in [1000, 10000, 100000] {
		sw := time.new_stopwatch()
		mut t := build_suffix_tree(pi_str[..number] + '$', 58)
		t.get_longest_repeated_substring('first ${number} d.p. of Pi')
		eprintln('  (this took ${sw.elapsed().milliseconds()}ms)')
	}
	println('\nTimings are written to stderr.')
}
