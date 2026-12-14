// Rosetta Code: Tree datastructures - https://rosettacode.org/wiki/Tree_datastructures
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

const int WIDTH = 25;

// nest form: a name and a (possibly empty) list of child nodes
struct Node
{
    String name;
    Node*[4] kids;
    int nkids;
}

// indent form: an ordered list of (depth, name)
struct Item
{
    int depth;
    String name;
}

fn void add_kid(Node* parent, Node* kid)
{
    parent.kids[parent.nkids] = kid;
    parent.nkids++;
}

fn int to_indent(Node* node, int depth, Item[] flat, int n)
{
    flat[n] = { depth, node.name };
    n++;
    for (int i = 0; i < node.nkids; i++)
    {
        n = to_indent(node.kids[i], depth + 1, flat, n);
    }
    return n;
}

// Consumes the items at this depth from pos on, adding them (and their descendants) to parent.
fn void to_nest(Item[] flat, int count, int* pos, int depth, Node* parent, Node[] pool, int* used)
{
    while (*pos < count && flat[*pos].depth == depth)
    {
        Node* child = &pool[*used];
        *used += 1;
        child.name = flat[*pos].name;
        child.nkids = 0;
        *pos += 1;
        add_kid(parent, child);
        to_nest(flat, count, pos, depth + 1, child, pool, used);
    }
}

// Python repr of a nest node: ('name', [child, ...])
fn String repr_node(Node* n)
{
    return string::tformat("('%s', %s)", n.name, repr_list(n.kids[:n.nkids]));
}

fn String repr_list(Node*[] kids)
{
    DString s;
    s.tinit();
    s.append("[");
    foreach (i, k : kids)
    {
        if (i > 0) s.append(", ");
        s.append(repr_node(k));
    }
    s.append("]");
    return s.str_view();
}

// pprint with width 25: break what does not fit
fn String pp_node(Node* n, int indent, int allow)
{
    String r = repr_node(n);
    if (r.len <= (usz)(WIDTH - indent - allow)) return r;
    return string::tformat("('%s',\n%s%s)", n.name, spaces(indent + 1), pp_list(n.kids[:n.nkids], indent + 1, allow + 1));
}

fn String pp_list(Node*[] kids, int indent, int allow)
{
    String r = repr_list(kids);
    if (r.len <= (usz)(WIDTH - indent - allow)) return r;
    DString s;
    s.tinit();
    s.append("[");
    foreach (i, k : kids)
    {
        if (i > 0)
        {
            s.append(",\n");
            s.append(spaces(indent + 1));
        }
        s.append(pp_node(k, indent + 1, i == kids.len - 1 ? allow + 1 : 1));
    }
    s.append("]");
    return s.str_view();
}

fn String spaces(int n)
{
    DString s;
    s.tinit();
    for (int i = 0; i < n; i++) s.append(" ");
    return s.str_view();
}

fn String pp_indent(Item[] flat)
{
    DString one;
    one.tinit();
    DString many;
    many.tinit();
    one.append("[");
    many.append("[");
    foreach (i, it : flat)
    {
        String item = string::tformat("(%d, '%s')", it.depth, it.name);
        if (i > 0)
        {
            one.append(", ");
            many.append(",\n ");
        }
        one.append(item);
        many.append(item);
    }
    one.append("]");
    many.append("]");
    return one.len() <= (sz)WIDTH ? one.str_view() : many.str_view();
}

fn bool same(Node* a, Node* b)
{
    if (a.name != b.name || a.nkids != b.nkids) return false;
    for (int i = 0; i < a.nkids; i++)
    {
        if (!same(a.kids[i], b.kids[i])) return false;
    }
    return true;
}

fn void main()
{
    Node code = { "code", {}, 0 };
    Node comparison = { "comparison", {}, 0 };
    Node wiki = { "wiki", {}, 0 };
    Node trolling = { "trolling", {}, 0 };
    Node rocks = { "rocks", {}, 0 };
    Node mocks = { "mocks", {}, 0 };
    Node root = { "RosettaCode", {}, 0 };
    add_kid(&rocks, &code);
    add_kid(&rocks, &comparison);
    add_kid(&rocks, &wiki);
    add_kid(&mocks, &trolling);
    add_kid(&root, &rocks);
    add_kid(&root, &mocks);

    io::printn("Start Nest format:");
    io::printn(pp_node(&root, 0, 0));

    io::printn("\n... To Indent format:");
    Item[16] flat;
    int count = to_indent(&root, 0, &flat, 0);
    io::printn(pp_indent(flat[:count]));

    io::printn("\n... To Nest format:");
    Node[16] pool;
    int used = 0;
    int pos = 1;
    Node back = { flat[0].name, {}, 0 };
    to_nest(&flat, count, &pos, 1, &back, &pool, &used);
    io::printn(pp_node(&back, 0, 0));

    if (!same(&root, &back)) io::printn("Whoops round-trip issues");
}
