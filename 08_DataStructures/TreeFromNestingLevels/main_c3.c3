// Rosetta Code: Tree from nesting levels - https://rosettacode.org/wiki/Tree_from_nesting_levels
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Python's pprint (width 9) is reproduced by format().
import std::io;
import std::core::dstring;

struct Node
{
    bool leaf;
    int val;
    Node*[16] kids;
    int n;
}

fn Node* new_node(bool leaf, int val)
{
    Node* p = mem::tnew(Node);
    p.leaf = leaf;
    p.val = val;
    p.n = 0;
    return p;
}

// Python's to_tree: returns the index reached; *out is the list built.
fn int to_tree(int[] x, int start, int depth, Node** out)
{
    int index = start;
    Node* so_far = new_node(false, 0);
    while (index < x.len)
    {
        int t = x[index];
        if (t == depth)
        {
            so_far.kids[so_far.n++] = new_node(true, t);
        }
        else if (t > depth)
        {
            Node* deeper;
            index = to_tree(x, index, depth + 1, &deeper);
            so_far.kids[so_far.n++] = deeper;
        }
        else
        {
            index -= 1;
            break;
        }
        index += 1;
    }
    *out = so_far;
    return index;
}

fn void repr(Node* n, DString* sb)
{
    if (n.leaf)
    {
        sb.appendf("%d", n.val);
        return;
    }
    sb.append_char('[');
    for (int i = 0; i < n.n; i++)
    {
        if (i > 0) sb.append(", ");
        repr(n.kids[i], sb);
    }
    sb.append_char(']');
}

// pprint's _format with width 9
fn void format(Node* n, int indent, int allow, DString* out)
{
    DString one = dstring::temp();
    repr(n, &one);
    if (n.leaf || n.n == 0 || (int)one.len() <= 9 - indent - allow)
    {
        out.append(one.str_view());
        return;
    }
    out.append_char('[');
    for (int i = 0; i < n.n; i++)
    {
        if (i > 0)
        {
            out.append(",\n");
            for (int j = 0; j < indent + 1; j++) out.append_char(' ');
        }
        format(n.kids[i], indent + 1, i == n.n - 1 ? allow + 1 : 1, out);
    }
    out.append_char(']');
}

fn void show(int[] flat)
{
    Node* flat_node = new_node(false, 0);
    foreach (v : flat) flat_node.kids[flat_node.n++] = new_node(true, v);
    Node* nest;
    to_tree(flat, 0, 1, &nest);
    DString a = dstring::temp();
    repr(flat_node, &a);
    DString b = dstring::temp();
    repr(nest, &b);
    io::printfn("%s NESTS TO: %s", a.str_view(), b.str_view());
    DString text = dstring::temp();
    format(nest, 0, 0, &text);
    io::print(" OR ");
    foreach (c : text.str_view())
    {
        if (c == '\n')
        {
            io::print("\n    ");
        }
        else
        {
            io::printf("%c", c);
        }
    }
    io::printn("\n");
}

fn void main()
{
    int[] e0;
    int[3] e1 = { 1, 2, 4 };
    int[4] e2 = { 3, 1, 3, 1 };
    int[4] e3 = { 1, 2, 3, 1 };
    int[4] e4 = { 3, 2, 1, 3 };
    int[8] e5 = { 3, 3, 3, 1, 1, 3, 3, 3 };
    show(e0);
    show(&e1);
    show(&e2);
    show(&e3);
    show(&e4);
    show(&e5);
}
