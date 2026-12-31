// Rosetta Code: Ukkonen’s suffix tree construction - https://rosettacode.org/wiki/Ukkonen%E2%80%99s_suffix_tree_construction
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::io::file;
import std::time::clock;

const int LEAF = -2; // an end of LEAF means "the current leaf_end"

int max_char = 128;
String text;
int size;

// node arrays; node 0 is the root, so a child slot of 0 means "no child"
int[] start_a;
int[] end_a;
int[] link_a;
int[] sidx_a;
int[] child;
int node_count;

int root;
int last_new_node;
int active_node;
int active_edge;
int active_length;
int remaining_suffix_count;
int leaf_end;
int max_height;
int substring_start_index;

fn int new_node(int start, int end)
{
    int n = node_count++;
    start_a[n] = start;
    end_a[n] = end;
    link_a[n] = root;
    sidx_a[n] = -1;
    return n;
}

fn int edge_length(int n)
{
    if (n == root) return 0;
    int e = end_a[n] == LEAF ? leaf_end : end_a[n];
    return e - start_a[n] + 1;
}

fn bool walk_down(int curr)
{
    int len = edge_length(curr);
    if (active_length >= len)
    {
        active_edge += len;
        active_length -= len;
        active_node = curr;
        return true;
    }
    return false;
}

fn void extend_suffix_tree(int pos)
{
    int c = text[pos];
    leaf_end = pos;
    remaining_suffix_count++;
    last_new_node = -1;
    while (remaining_suffix_count > 0)
    {
        if (active_length == 0) active_edge = pos;
        int idx = active_node * max_char + text[active_edge];
        if (child[idx] == 0)
        {
            child[idx] = new_node(pos, LEAF);
            if (last_new_node != -1)
            {
                link_a[last_new_node] = active_node;
                last_new_node = -1;
            }
        }
        else
        {
            int next = child[idx];
            if (walk_down(next)) continue;
            if (text[start_a[next] + active_length] == c)
            {
                if (last_new_node != -1 && active_node != root)
                {
                    link_a[last_new_node] = active_node;
                    last_new_node = -1;
                }
                active_length++;
                break;
            }
            int split = new_node(start_a[next], start_a[next] + active_length - 1);
            child[active_node * max_char + text[active_edge]] = split;
            child[split * max_char + c] = new_node(pos, LEAF);
            start_a[next] += active_length;
            child[split * max_char + text[start_a[next]]] = next;
            if (last_new_node != -1) link_a[last_new_node] = split;
            last_new_node = split;
        }
        remaining_suffix_count--;
        if (active_node == root && active_length > 0)
        {
            active_length--;
            active_edge = pos - remaining_suffix_count + 1;
        }
        else if (active_node != root)
        {
            active_node = link_a[active_node];
        }
    }
}

fn void set_suffix_index_by_dfs(int n, int label_height)
{
    bool is_leaf = true;
    for (int i = 0; i < max_char; i++)
    {
        int c = child[n * max_char + i];
        if (c != 0)
        {
            is_leaf = false;
            set_suffix_index_by_dfs(c, label_height + edge_length(c));
        }
    }
    if (is_leaf) sidx_a[n] = size - label_height;
}

fn void build_suffix_tree(String s, int alphabet)
{
    text = s;
    max_char = alphabet;
    size = (int)s.len;
    int max_nodes = 2 * size + 2;
    start_a = mem::new_array(int, max_nodes);
    end_a = mem::new_array(int, max_nodes);
    link_a = mem::new_array(int, max_nodes);
    sidx_a = mem::new_array(int, max_nodes);
    child = mem::new_array(int, (usz)max_nodes * (usz)max_char);
    node_count = 0;
    root = 0;
    root = new_node(-1, -1);
    active_node = root;
    active_edge = -1;
    active_length = 0;
    remaining_suffix_count = 0;
    leaf_end = -1;
    for (int i = 0; i < size; i++) extend_suffix_tree(i);
    set_suffix_index_by_dfs(root, 0);
}

fn void free_suffix_tree()
{
    mem::free(start_a.ptr);
    mem::free(end_a.ptr);
    mem::free(link_a.ptr);
    mem::free(sidx_a.ptr);
    mem::free(child.ptr);
}

fn void do_traversal(int n, int label_height)
{
    if (sidx_a[n] == -1)
    {
        for (int i = 0; i < max_char; i++)
        {
            int c = child[n * max_char + i];
            if (c != 0) do_traversal(c, label_height + edge_length(c));
        }
    }
    else if (sidx_a[n] > -1 && max_height < label_height - edge_length(n))
    {
        max_height = label_height - edge_length(n);
        substring_start_index = sidx_a[n];
    }
}

fn void get_longest_repeated_substring(String label)
{
    max_height = 0;
    substring_start_index = 0;
    do_traversal(root, 0);
    String shown = label.len == 0 ? text : label;
    if (max_height == 0)
    {
        io::printfn("  %s is: No repeated substring", shown);
    }
    else
    {
        io::printfn("  %s is: %s", shown, text[substring_start_index:max_height]);
    }
}

fn void main()
{
    String[] tests = { "GEEKSFORGEEKS$", "AAAAAAAAAA$", "ABCDEFG$", "ABABABA$",
                       "ATCGATCGA$", "banana$", "abcpqrabpqpq$", "pqrpqpqabab$" };
    io::printn("Longest Repeated Substring in:\n");
    foreach (t : tests)
    {
        build_suffix_tree(t, 128);
        get_longest_repeated_substring("");
        free_suffix_tree();
    }
    io::printn("");

    char[] pi_data = file::load_temp("rsc/piDigits.txt")!!;
    int[3] numbers = { 1000, 10000, 100000 };
    foreach (number : numbers)
    {
        Clock start = clock::now();
        char[] s = mem::new_array(char, (usz)number + 1);
        for (int i = 0; i < number; i++) s[i] = pi_data[i];
        s[number] = '$';
        build_suffix_tree((String)s, 58);
        get_longest_repeated_substring(string::tformat("first %d d.p. of Pi", number));
        free_suffix_tree();
        mem::free(s.ptr);
        io::eprintfn("  (this took %.0fms)", (double)(start.mark()) / 1000000.0);
    }
    io::printn("\nTimings are written to stderr.");
}
