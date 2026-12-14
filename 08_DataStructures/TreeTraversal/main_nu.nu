# Rosetta Code: Tree traversal - https://rosettacode.org/wiki/Tree_traversal
# Transliterated from main_js.js (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def node [value: int, left: any, right: any] {
    {value: $value, left: $left, right: $right}
}

def preorder [n: any] {
    if $n == null { [] } else {
        [$n.value] ++ (preorder $n.left) ++ (preorder $n.right)
    }
}

def inorder [n: any] {
    if $n == null { [] } else {
        (inorder $n.left) ++ [$n.value] ++ (inorder $n.right)
    }
}

def postorder [n: any] {
    if $n == null { [] } else {
        (postorder $n.left) ++ (postorder $n.right) ++ [$n.value]
    }
}

# right, left, node
def reverse-preorder [n: any] {
    if $n == null { [] } else {
        (reverse-preorder $n.right) ++ (reverse-preorder $n.left) ++ [$n.value]
    }
}

def levelorder [root: any] {
    mut queue = [$root]
    mut out = []
    while ($queue | length) > 0 {
        let n = ($queue | first)
        $queue = ($queue | skip 1)
        $out = ($out | append $n.value)
        if $n.left != null { $queue = ($queue | append $n.left) }
        if $n.right != null { $queue = ($queue | append $n.right) }
    }
    $out
}

# level order, read backwards
def bottom-up-order [root: any] {
    levelorder $root | reverse
}

def show [label: string, values: list<int>] {
    print $"($label) ($values | str join ' ')"
}

let tree = (node 1
    (node 2 (node 4 (node 7 null null) null) (node 5 null null))
    (node 3 (node 6 (node 8 null null) (node 9 null null)) null))

show "  preorder:" (preorder $tree)
show "   inorder:" (inorder $tree)
show " postorder:" (postorder $tree)
show "levelorder:" (levelorder $tree)
print ""
print "The generalisation of function dfs allows:"
show "    reverse_preorder:" (reverse-preorder $tree)
print "The generalisation of function ls allows:"
show "     bottom_up_order:" (bottom-up-order $tree)
