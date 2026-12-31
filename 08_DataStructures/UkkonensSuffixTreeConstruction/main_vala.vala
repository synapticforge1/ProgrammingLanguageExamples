// Rosetta Code: Ukkonen’s suffix tree construction - https://rosettacode.org/wiki/Ukkonen%E2%80%99s_suffix_tree_construction
// Transliterated from main_go.go (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

// Node arrays; node 0 is the root, so a child slot of 0 means "no child".
class SuffixTree {
    const int LEAF = -2; // an end of LEAF means "the current leaf_end"

    int max_char;
    string text;
    int size;
    int[] start_a;
    int[] end_a;
    int[] link_a;
    int[] sidx_a;
    int[] child;
    int node_count = 0;
    int root = 0;
    int last_new_node = -1;
    int active_node = 0;
    int active_edge = -1;
    int active_length = 0;
    int remaining_suffix_count = 0;
    int leaf_end = -1;
    int max_height = 0;
    int substring_start_index = 0;

    public SuffixTree (string s, int alphabet) {
        text = s;
        max_char = alphabet;
        size = s.length;
        int max_nodes = 2 * size + 2;
        start_a = new int[max_nodes];
        end_a = new int[max_nodes];
        link_a = new int[max_nodes];
        sidx_a = new int[max_nodes];
        child = new int[max_nodes * max_char];
        root = new_node (-1, -1);
        active_node = root;
        for (int i = 0; i < size; i++) {
            extend_suffix_tree (i);
        }
        set_suffix_index_by_dfs (root, 0);
    }

    int new_node (int start, int end) {
        int n = node_count++;
        start_a[n] = start;
        end_a[n] = end;
        link_a[n] = root;
        sidx_a[n] = -1;
        return n;
    }

    int edge_length (int n) {
        if (n == root) {
            return 0;
        }
        return (end_a[n] == LEAF ? leaf_end : end_a[n]) - start_a[n] + 1;
    }

    bool walk_down (int curr) {
        int len = edge_length (curr);
        if (active_length >= len) {
            active_edge += len;
            active_length -= len;
            active_node = curr;
            return true;
        }
        return false;
    }

    void extend_suffix_tree (int pos) {
        int c = text[pos];
        leaf_end = pos;
        remaining_suffix_count++;
        last_new_node = -1;
        while (remaining_suffix_count > 0) {
            if (active_length == 0) {
                active_edge = pos;
            }
            int idx = active_node * max_char + text[active_edge];
            if (child[idx] == 0) {
                child[idx] = new_node (pos, LEAF);
                if (last_new_node != -1) {
                    link_a[last_new_node] = active_node;
                    last_new_node = -1;
                }
            } else {
                int next = child[idx];
                if (walk_down (next)) {
                    continue;
                }
                if (text[start_a[next] + active_length] == c) {
                    if (last_new_node != -1 && active_node != root) {
                        link_a[last_new_node] = active_node;
                        last_new_node = -1;
                    }
                    active_length++;
                    break;
                }
                int split = new_node (start_a[next], start_a[next] + active_length - 1);
                child[active_node * max_char + text[active_edge]] = split;
                child[split * max_char + c] = new_node (pos, LEAF);
                start_a[next] += active_length;
                child[split * max_char + text[start_a[next]]] = next;
                if (last_new_node != -1) {
                    link_a[last_new_node] = split;
                }
                last_new_node = split;
            }
            remaining_suffix_count--;
            if (active_node == root && active_length > 0) {
                active_length--;
                active_edge = pos - remaining_suffix_count + 1;
            } else if (active_node != root) {
                active_node = link_a[active_node];
            }
        }
    }

    void set_suffix_index_by_dfs (int n, int label_height) {
        bool is_leaf = true;
        for (int i = 0; i < max_char; i++) {
            int c = child[n * max_char + i];
            if (c != 0) {
                is_leaf = false;
                set_suffix_index_by_dfs (c, label_height + edge_length (c));
            }
        }
        if (is_leaf) {
            sidx_a[n] = size - label_height;
        }
    }

    void do_traversal (int n, int label_height) {
        if (sidx_a[n] == -1) {
            for (int i = 0; i < max_char; i++) {
                int c = child[n * max_char + i];
                if (c != 0) {
                    do_traversal (c, label_height + edge_length (c));
                }
            }
        } else if (sidx_a[n] > -1 && max_height < label_height - edge_length (n)) {
            max_height = label_height - edge_length (n);
            substring_start_index = sidx_a[n];
        }
    }

    public void get_longest_repeated_substring (string label) {
        max_height = 0;
        substring_start_index = 0;
        do_traversal (root, 0);
        string shown = label.length == 0 ? text : label;
        if (max_height == 0) {
            print ("  %s is: No repeated substring\n", shown);
        } else {
            print ("  %s is: %s\n", shown, text.substring (substring_start_index, max_height));
        }
    }
}

void main () {
    string[] tests = { "GEEKSFORGEEKS$", "AAAAAAAAAA$", "ABCDEFG$", "ABABABA$",
                       "ATCGATCGA$", "banana$", "abcpqrabpqpq$", "pqrpqpqabab$" };
    print ("Longest Repeated Substring in:\n\n");
    foreach (string t in tests) {
        new SuffixTree (t, 128).get_longest_repeated_substring ("");
    }
    print ("\n");

    string contents;
    try {
        FileUtils.get_contents ("rsc/piDigits.txt", out contents);
    } catch (FileError e) {
        stderr.printf ("%s\n", e.message);
        return;
    }
    string pi_str = contents.strip ();
    int[] numbers = { 1000, 10000, 100000 };
    foreach (int number in numbers) {
        int64 start = get_monotonic_time ();
        var tree = new SuffixTree (pi_str.substring (0, number) + "$", 58);
        tree.get_longest_repeated_substring ("first %d d.p. of Pi".printf (number));
        stderr.printf ("  (this took %lldms)\n", (get_monotonic_time () - start) / 1000);
    }
    print ("\nTimings are written to stderr.\n");
}
