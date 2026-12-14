// Rosetta Code: Huffman coding - https://rosettacode.org/wiki/Huffman_coding
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Queue ties break on the lowest symbol (as in the Python version), so every language prints the same table.
struct Node {
	sym   int // byte value, or -1 for internal nodes
	left  int
	right int
}

struct QItem {
	weight int
	key    u8 // first symbol of the subtree: the tie-break
	node   int
}

struct Row {
	sym  u8
	code string
}

fn less(a QItem, b QItem) bool {
	return a.weight < b.weight || (a.weight == b.weight && a.key < b.key)
}

fn main() {
	text := 'this is an example for huffman encoding'
	mut freq := map[u8]int{}
	for ch in text.bytes() {
		freq[ch]++
	}
	mut chars := freq.keys()
	chars.sort()

	mut nodes := []Node{}
	mut queue := []QItem{}
	for ch in chars {
		nodes << Node{int(ch), -1, -1}
		queue << QItem{freq[ch], ch, nodes.len - 1}
	}

	// Repeatedly extract the two lowest (weight, key) items and merge.
	for queue.len > 1 {
		mut i1 := 0
		for i in 1 .. queue.len {
			if less(queue[i], queue[i1]) {
				i1 = i
			}
		}
		first := queue[i1]
		queue.delete(i1)
		mut i2 := 0
		for i in 1 .. queue.len {
			if less(queue[i], queue[i2]) {
				i2 = i
			}
		}
		second := queue[i2]
		queue.delete(i2)
		nodes << Node{-1, first.node, second.node}
		queue << QItem{first.weight + second.weight, first.key, nodes.len - 1}
	}

	mut codes := map[u8]string{}
	assign(nodes, queue[0].node, '', mut codes)

	// Shortest code first, then by symbol.
	mut rows := []Row{}
	for ch in chars {
		rows << Row{ch, codes[ch]}
	}
	rows.sort_with_compare(fn (a &Row, b &Row) int {
		if a.code.len != b.code.len {
			return if a.code.len < b.code.len { -1 } else { 1 }
		}
		return if a.sym < b.sym { -1 } else { 1 }
	})

	println('Symbol\tWeight\tHuffman Code')
	for r in rows {
		println('${r.sym.ascii_str()}\t\t${freq[r.sym]}\t\t${r.code}')
	}

	// Decode and verify the round trip (prints nothing).
	mut encoded := ''
	for ch in text.bytes() {
		encoded += codes[ch]
	}
	mut rev := map[string]u8{}
	for ch, code in codes {
		rev[code] = ch
	}
	mut decoded := []u8{}
	mut cur := ''
	for bit in encoded.bytes() {
		cur += bit.ascii_str()
		if cur in rev {
			decoded << rev[cur]
			cur = ''
		}
	}
	assert decoded.bytestr() == text
}

fn assign(nodes []Node, idx int, prefix string, mut codes map[u8]string) {
	node := nodes[idx]
	if node.sym >= 0 {
		codes[u8(node.sym)] = prefix
		return
	}
	assign(nodes, node.left, prefix + '0', mut codes)
	assign(nodes, node.right, prefix + '1', mut codes)
}
