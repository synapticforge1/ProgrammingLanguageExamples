// Rosetta Code: Tree traversal - https://rosettacode.org/wiki/Tree_traversal
// Transliterated from main_java.java (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Node {
    public int value;
    public Node? left;
    public Node? right;

    public Node (int value, Node? left = null, Node? right = null) {
        this.value = value;
        this.left = left;
        this.right = right;
    }
}

delegate void Visit (int value);

void preorder (Node? n, Visit visit) {
    if (n == null) return;
    visit (n.value);
    preorder (n.left, visit);
    preorder (n.right, visit);
}

void inorder (Node? n, Visit visit) {
    if (n == null) return;
    inorder (n.left, visit);
    visit (n.value);
    inorder (n.right, visit);
}

void postorder (Node? n, Visit visit) {
    if (n == null) return;
    postorder (n.left, visit);
    postorder (n.right, visit);
    visit (n.value);
}

// right, left, node
void reverse_preorder (Node? n, Visit visit) {
    if (n == null) return;
    reverse_preorder (n.right, visit);
    reverse_preorder (n.left, visit);
    visit (n.value);
}

void levelorder (Node root, Visit visit) {
    var queue = new Queue<Node> ();
    queue.push (root);
    while (!queue.is_empty ()) {
        Node n = queue.pop ();
        visit (n.value);
        if (n.left != null) queue.push (n.left);
        if (n.right != null) queue.push (n.right);
    }
}

// minimal FIFO queue (GLib only; no libgee)
class Queue<T> {
    private T[] items = {};
    private int head = 0;

    public void push (T item) {
        items += item;
    }

    public T pop () {
        return items[head++];
    }

    public bool is_empty () {
        return head >= items.length;
    }
}

// level order, collected and read backwards
void bottom_up_order (Node root, Visit visit) {
    int[] seen = {};
    levelorder (root, (v) => { seen += v; });
    for (int i = seen.length - 1; i >= 0; i--) {
        visit (seen[i]);
    }
}

void print_value (int v) {
    print ("%d ", v);
}

void main () {
    var tree = new Node (1,
        new Node (2, new Node (4, new Node (7)), new Node (5)),
        new Node (3, new Node (6, new Node (8), new Node (9))));

    print ("  preorder: ");
    preorder (tree, print_value);
    print ("\n   inorder: ");
    inorder (tree, print_value);
    print ("\n postorder: ");
    postorder (tree, print_value);
    print ("\nlevelorder: ");
    levelorder (tree, print_value);
    print ("\n\nThe generalisation of function dfs allows:\n");
    print ("    reverse_preorder: ");
    reverse_preorder (tree, print_value);
    print ("\nThe generalisation of function ls allows:\n");
    print ("     bottom_up_order: ");
    bottom_up_order (tree, print_value);
    print ("\n");
}
