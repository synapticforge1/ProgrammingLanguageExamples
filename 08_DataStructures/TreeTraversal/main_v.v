// Rosetta Code: Tree traversal - https://rosettacode.org/wiki/Tree_traversal
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
@[heap]
struct Node {
	val   int
	left  &Node = unsafe { nil }
	right &Node = unsafe { nil }
}

fn node(v int, l &Node, r &Node) &Node {
	return &Node{
		val: v
		left: l
		right: r
	}
}

fn leaf(v int) &Node {
	return &Node{
		val: v
	}
}

fn preorder(n &Node, mut out []int) {
	if n == unsafe { nil } {
		return
	}
	out << n.val
	preorder(n.left, mut out)
	preorder(n.right, mut out)
}

fn inorder(n &Node, mut out []int) {
	if n == unsafe { nil } {
		return
	}
	inorder(n.left, mut out)
	out << n.val
	inorder(n.right, mut out)
}

fn postorder(n &Node, mut out []int) {
	if n == unsafe { nil } {
		return
	}
	postorder(n.left, mut out)
	postorder(n.right, mut out)
	out << n.val
}

// right, left, node
fn reverse_preorder(n &Node, mut out []int) {
	if n == unsafe { nil } {
		return
	}
	reverse_preorder(n.right, mut out)
	reverse_preorder(n.left, mut out)
	out << n.val
}

fn level_order(root &Node) []int {
	mut out := []int{}
	mut queue := [root]
	for queue.len > 0 {
		n := queue[0]
		queue.delete(0)
		out << n.val
		if n.left != unsafe { nil } {
			queue << n.left
		}
		if n.right != unsafe { nil } {
			queue << n.right
		}
	}
	return out
}

fn join(a []int) string {
	mut parts := []string{}
	for v in a {
		parts << v.str()
	}
	return parts.join(' ')
}

fn main() {
	//         1
	//        / \
	//       2   3
	//      / \ /
	//     4  5 6
	//    /    / \
	//   7    8   9
	root := node(1, node(2, node(4, leaf(7), unsafe { nil }), leaf(5)), node(3, node(6,
		leaf(8), leaf(9)), unsafe { nil }))
	mut pre, mut ino, mut post, mut rev := []int{}, []int{}, []int{}, []int{}
	preorder(root, mut pre)
	inorder(root, mut ino)
	postorder(root, mut post)
	reverse_preorder(root, mut rev)
	lev := level_order(root)
	println('  preorder: ${join(pre)}')
	println('   inorder: ${join(ino)}')
	println(' postorder: ${join(post)}')
	println('levelorder: ${join(lev)}')
	println('')
	println('The generalisation of function dfs allows:')
	println('    reverse_preorder: ${join(rev)}')
	println('The generalisation of function ls allows:')
	println('     bottom_up_order: ${join(lev.reverse())}')
}
