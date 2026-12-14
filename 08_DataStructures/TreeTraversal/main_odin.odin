// Rosetta Code: Tree traversal - https://rosettacode.org/wiki/Tree_traversal
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"

Node :: struct {
	value:       int,
	left, right: ^Node,
}

make_node :: proc(value: int, left: ^Node = nil, right: ^Node = nil) -> ^Node {
	n := new(Node)
	n.value = value
	n.left = left
	n.right = right
	return n
}

preorder :: proc(n: ^Node, visit: proc(int)) {
	if n == nil {return}
	visit(n.value)
	preorder(n.left, visit)
	preorder(n.right, visit)
}

inorder :: proc(n: ^Node, visit: proc(int)) {
	if n == nil {return}
	inorder(n.left, visit)
	visit(n.value)
	inorder(n.right, visit)
}

postorder :: proc(n: ^Node, visit: proc(int)) {
	if n == nil {return}
	postorder(n.left, visit)
	postorder(n.right, visit)
	visit(n.value)
}

// right, left, node
reverse_preorder :: proc(n: ^Node, visit: proc(int)) {
	if n == nil {return}
	reverse_preorder(n.right, visit)
	reverse_preorder(n.left, visit)
	visit(n.value)
}

levelorder :: proc(root: ^Node, visit: proc(int)) {
	if root == nil {return}
	queue: [dynamic]^Node
	defer delete(queue)
	append(&queue, root)
	head := 0
	for head < len(queue) {
		n := queue[head]
		head += 1
		visit(n.value)
		if n.left != nil {append(&queue, n.left)}
		if n.right != nil {append(&queue, n.right)}
	}
}

// level order, collected and read backwards
seen: [dynamic]int

collect :: proc(v: int) {
	append(&seen, v)
}

bottom_up_order :: proc(root: ^Node, visit: proc(int)) {
	clear(&seen)
	levelorder(root, collect)
	for i := len(seen) - 1; i >= 0; i -= 1 {
		visit(seen[i])
	}
}

visitor :: proc(v: int) {
	fmt.printf("%d ", v)
}

main :: proc() {
	tree := make_node(1,
		make_node(2,
			make_node(4, make_node(7)),
			make_node(5)),
		make_node(3,
			make_node(6, make_node(8), make_node(9))))

	fmt.print("  preorder: ")
	preorder(tree, visitor)
	fmt.println()
	fmt.print("   inorder: ")
	inorder(tree, visitor)
	fmt.println()
	fmt.print(" postorder: ")
	postorder(tree, visitor)
	fmt.println()
	fmt.print("levelorder: ")
	levelorder(tree, visitor)
	fmt.println()

	fmt.println()
	fmt.println("The generalisation of function dfs allows:")
	fmt.print("    reverse_preorder: ")
	reverse_preorder(tree, visitor)
	fmt.println()
	fmt.println("The generalisation of function ls allows:")
	fmt.print("     bottom_up_order: ")
	bottom_up_order(tree, visitor)
	fmt.println()
}
