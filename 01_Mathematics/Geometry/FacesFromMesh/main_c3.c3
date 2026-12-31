// Rosetta Code: Faces from a mesh - https://rosettacode.org/wiki/Faces_from_a_mesh
// Transliterated from main_ts.ts (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

alias Edge = int[2];

fn bool rotation_equal(int[] a, int[] b)
{
    usz n = a.len;
    for (usz r = 0; r < n; r++)
    {
        bool ok = true;
        for (usz i = 0; i < n; i++)
        {
            if (a[(r + i) % n] != b[i])
            {
                ok = false;
                break;
            }
        }
        if (ok) return true;
    }
    return false;
}

fn bool contains(int[] a, int x)
{
    foreach (y : a)
    {
        if (y == x) return true;
    }
    return false;
}

// Checks if two perimeters are equal by rotation or reflection.
fn bool perim_equal(int[] p1, int[] p2)
{
    if (p1.len != p2.len) return false;
    foreach (x : p1)
    {
        if (!contains(p2, x)) return false;
    }
    foreach (x : p2)
    {
        if (!contains(p1, x)) return false;
    }
    if (rotation_equal(p1, p2)) return true;
    int[16] rev;
    for (usz i = 0; i < p2.len; i++)
    {
        rev[i] = p2[p2.len - 1 - i];
    }
    return rotation_equal(p1, rev[:p2.len]);
}

fn bool edge_less(Edge x, Edge y)
{
    if (x[0] != y[0]) return x[0] < y[0];
    return x[1] < y[1];
}

fn void sort_edges(Edge[] edges)
{
    for (usz i = 1; i < edges.len; i++)
    {
        Edge x = edges[i];
        usz j = i;
        while (j > 0 && edge_less(x, edges[j - 1]))
        {
            edges[j] = edges[j - 1];
            j--;
        }
        edges[j] = x;
    }
}

// Converts a collection of edges into an ordered perimeter sequence; false when the format is invalid.
fn bool edge_to_periphery(Edge[] src, int[] p, usz* count)
{
    Edge[16] buf;
    usz total = src.len;
    for (usz i = 0; i < total; i++)
    {
        buf[i] = src[i];
    }
    sort_edges(buf[:total]);
    p[0] = buf[0][0];
    p[1] = buf[0][1];
    usz n = 2;
    int last = buf[0][1];
    usz left = total - 1;
    while (left > 0)
    {
        bool found = false;
        for (usz k = 0; k < left; k++)
        {
            int i = buf[1 + k][0];
            int j = buf[1 + k][1];
            int next;
            if (i == last)
            {
                next = j;
            }
            else if (j == last)
            {
                next = i;
            }
            else
            {
                continue;
            }
            p[n] = next;
            n++;
            last = next;
            for (usz m = k; m + 1 < left; m++)
            {
                buf[1 + m] = buf[2 + m];
            }
            left--;
            found = true;
            break;
        }
        if (!found) return false;
    }
    *count = n - 1;
    return true;
}

fn void main()
{
    int[3] q = { 8, 1, 3 };
    int[3] r = { 1, 3, 8 };
    int[7] u = { 18, 8, 14, 10, 12, 17, 19 };
    int[7] v = { 8, 14, 10, 12, 17, 19, 18 };
    io::printn("Perimeter format equality checks:");
    io::printfn("  Q %s R", perim_equal(&q, &r) ? "==" : "!=");
    io::printfn("  U %s V", perim_equal(&u, &v) ? "==" : "!=");

    io::printn("\nEdge to perimeter format translations:");
    Edge[3] e = { { 1, 11 }, { 7, 11 }, { 1, 7 } };
    Edge[4] f = { { 11, 23 }, { 1, 17 }, { 17, 23 }, { 1, 11 } };
    Edge[7] g = { { 8, 14 }, { 17, 19 }, { 10, 12 }, { 10, 14 }, { 12, 17 }, { 8, 18 }, { 18, 19 } };
    Edge[4] h = { { 1, 3 }, { 9, 11 }, { 3, 11 }, { 1, 11 } };
    Edge[][4] faces = { &e, &f, &g, &h };
    String names = "EFGH";
    foreach (k, face : faces)
    {
        Edge[16] shown;
        for (usz i = 0; i < face.len; i++)
        {
            shown[i] = face[i];
        }
        sort_edges(shown[:face.len]);
        io::printf("  %c: {", names[k]);
        for (usz i = 0; i < face.len; i++)
        {
            if (i > 0) io::print(", ");
            io::printf("(%d, %d)", shown[i][0], shown[i][1]);
        }
        io::printn("}");
        int[16] perim;
        usz count = 0;
        if (edge_to_periphery(face, &perim, &count))
        {
            io::print("     -> [");
            for (usz i = 0; i < count; i++)
            {
                if (i > 0) io::print(", ");
                io::printf("%d", perim[i]);
            }
            io::printn("]");
        }
        else
        {
            io::printn("     -> >>>Error! Invalid edge format<<<");
        }
    }
}
