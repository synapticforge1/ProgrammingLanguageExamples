// Rosetta Code: Faces from a mesh - https://rosettacode.org/wiki/Faces_from_a_mesh
// Transliterated from main_ts.ts (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Edges are flat int arrays of (a, b) pairs.
bool rotation_equal (int[] a, int[] b) {
    int n = a.length;
    for (int r = 0; r < n; r++) {
        bool ok = true;
        for (int i = 0; i < n; i++) {
            if (a[(r + i) % n] != b[i]) {
                ok = false;
                break;
            }
        }
        if (ok) {
            return true;
        }
    }
    return false;
}

bool contains (int[] a, int x) {
    foreach (int y in a) {
        if (y == x) {
            return true;
        }
    }
    return false;
}

// Checks if two perimeters are equal by rotation or reflection.
bool perim_equal (int[] p1, int[] p2) {
    if (p1.length != p2.length) {
        return false;
    }
    foreach (int x in p1) {
        if (!contains (p2, x)) {
            return false;
        }
    }
    foreach (int x in p2) {
        if (!contains (p1, x)) {
            return false;
        }
    }
    if (rotation_equal (p1, p2)) {
        return true;
    }
    int[] rev = new int[p2.length];
    for (int i = 0; i < p2.length; i++) {
        rev[i] = p2[p2.length - 1 - i];
    }
    return rotation_equal (p1, rev);
}

int[] sort_edges (int[] e) {
    int n = e.length / 2;
    int[] s = new int[e.length];
    for (int i = 0; i < e.length; i++) {
        s[i] = e[i];
    }
    for (int i = 1; i < n; i++) {
        int xa = s[2 * i];
        int xb = s[2 * i + 1];
        int j = i;
        while (j > 0 && (xa < s[2 * (j - 1)] || (xa == s[2 * (j - 1)] && xb < s[2 * (j - 1) + 1]))) {
            s[2 * j] = s[2 * (j - 1)];
            s[2 * j + 1] = s[2 * (j - 1) + 1];
            j--;
        }
        s[2 * j] = xa;
        s[2 * j + 1] = xb;
    }
    return s;
}

// Converts a collection of edges into an ordered perimeter sequence; false when the format is invalid.
bool edge_to_periphery (int[] src, out int[] result) {
    int[] edges = sort_edges (src);
    int total = edges.length / 2;
    int[] p = new int[total + 2];
    int count = 2;
    p[0] = edges[0];
    p[1] = edges[1];
    int last = edges[1];
    int left = total - 1;
    while (left > 0) {
        bool found = false;
        for (int k = 0; k < left; k++) {
            int i = edges[2 * (k + 1)];
            int j = edges[2 * (k + 1) + 1];
            int next;
            if (i == last) {
                next = j;
            } else if (j == last) {
                next = i;
            } else {
                continue;
            }
            p[count] = next;
            count++;
            last = next;
            for (int m = k; m + 1 < left; m++) {
                edges[2 * (m + 1)] = edges[2 * (m + 2)];
                edges[2 * (m + 1) + 1] = edges[2 * (m + 2) + 1];
            }
            left--;
            found = true;
            break;
        }
        if (!found) {
            result = new int[0];
            return false;
        }
    }
    result = new int[count - 1];
    for (int i = 0; i < count - 1; i++) {
        result[i] = p[i];
    }
    return true;
}

string list_text (int[] p) {
    string s = "[";
    for (int i = 0; i < p.length; i++) {
        if (i > 0) {
            s += ", ";
        }
        s += p[i].to_string ();
    }
    return s + "]";
}

string edges_text (int[] e) {
    int[] s = sort_edges (e);
    string t = "{";
    for (int i = 0; i < s.length / 2; i++) {
        if (i > 0) {
            t += ", ";
        }
        t += "(%d, %d)".printf (s[2 * i], s[2 * i + 1]);
    }
    return t + "}";
}

// the edge lists of E, F, G and H
int[] face (int k) {
    switch (k) {
    case 0:
        return { 1, 11, 7, 11, 1, 7 };
    case 1:
        return { 11, 23, 1, 17, 17, 23, 1, 11 };
    case 2:
        return { 8, 14, 17, 19, 10, 12, 10, 14, 12, 17, 8, 18, 18, 19 };
    default:
        return { 1, 3, 9, 11, 3, 11, 1, 11 };
    }
}

void main () {
    int[] q = { 8, 1, 3 };
    int[] r = { 1, 3, 8 };
    int[] u = { 18, 8, 14, 10, 12, 17, 19 };
    int[] v = { 8, 14, 10, 12, 17, 19, 18 };
    print ("Perimeter format equality checks:\n");
    print ("  Q %s R\n", perim_equal (q, r) ? "==" : "!=");
    print ("  U %s V\n", perim_equal (u, v) ? "==" : "!=");

    print ("\nEdge to perimeter format translations:\n");
    string names = "EFGH";
    for (int k = 0; k < 4; k++) {
        print ("  %s: %s\n", names.substring (k, 1), edges_text (face (k)));
        int[] perim;
        if (edge_to_periphery (face (k), out perim)) {
            print ("     -> %s\n", list_text (perim));
        } else {
            print ("     -> >>>Error! Invalid edge format<<<\n");
        }
    }
}
