// Rosetta Code: Closest-pair problem - https://rosettacode.org/wiki/Closest-pair_problem
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Grid algorithm of the Rosetta Code Go solution; a small open-addressing table stands in for the dict. The points come
// from the shared minstd generator (state starts at 1, state = state * 48271 mod 2147483647; a coordinate is
// (state mod 100000000) / 1e6, x then y).
import std::io;
import std::math;

struct Point
{
    double x;
    double y;
    long key;
}

struct Table
{
    long* keys;
    int* vals;
    bool* used;
    ulong mask;
}

fn Table table_new(int n)
{
    ulong cap = 16;
    while (cap < (ulong)(2 * n)) cap <<= 1;
    Table m;
    m.keys = mem::new_array(long, (sz)cap);
    m.vals = mem::new_array(int, (sz)cap);
    m.used = mem::new_array(bool, (sz)cap);
    m.mask = cap - 1;
    return m;
}

fn void table_free(Table* m)
{
    mem::free(m.keys);
    mem::free(m.vals);
    mem::free(m.used);
}

fn ulong table_slot(Table* m, long key)
{
    ulong h = (((ulong)key * 0x9E3779B97F4A7C15) >> 32) & m.mask;
    while (m.used[h] && m.keys[h] != key) h = (h + 1) & m.mask;
    return h;
}

fn int table_get(Table* m, long key, int missing)
{
    ulong h = table_slot(m, key);
    return m.used[h] ? m.vals[h] : missing;
}

fn void table_set(Table* m, long key, int val)
{
    ulong h = table_slot(m, key);
    m.used[h] = true;
    m.keys[h] = key;
    m.vals[h] = val;
}

fn double distance(Point* p1, Point* p2)
{
    double dx = p2.x - p1.x;
    double dy = p2.y - p1.y;
    return math::sqrt(dx * dx + dy * dy);
}

fn bool closest_pair(Point* s, int n, Point* r1, Point* r2)
{
    if (n < 2) return false;
    double scale = 100.0;
    double dxi = 0.0;
    Point* s2 = mem::new_array(Point, (sz)n);
    for (long j = 1;; j++)
    {
        int rp = (int)(j % n);
        Point xi = s[rp];
        dxi = 2 * scale;
        for (int p = 0; p < n; p++)
        {
            if (p != rp)
            {
                double dq = distance(&xi, &s[p]);
                if (dq < dxi) dxi = dq;
            }
        }
        double inv_b = 3 / dxi;
        long mx = (long)(scale * inv_b) + 1;
        Table hm = table_new(n);
        for (int ip = 0; ip < n; ip++)
        {
            long key = (long)(s[ip].x * inv_b) * mx + (long)(s[ip].y * inv_b);
            s[ip].key = key;
            table_set(&hm, key, table_get(&hm, key, 0) + 1);
        }
        int n2 = 0;
        long[9] nx = { -mx - 1, -mx, -mx + 1, -1, 0, 1, mx - 1, mx, mx + 1 };
        for (int i = 0; i < n; i++)
        {
            int nn = 0;
            for (int k = 0; k < 9; k++)
            {
                nn += table_get(&hm, s[i].key + nx[k], 0);
                if (nn > 1)
                {
                    s2[n2] = s[i];
                    n2++;
                    break;
                }
            }
        }
        table_free(&hm);
        if (n2 == 0) break;
        for (int i = 0; i < n2; i++) s[i] = s2[i];
        n = n2;
    }
    mem::free(s2);
    double inv_b2 = 1 / dxi;
    long mx2 = (long)(scale * inv_b2) + 1;
    Table hm2 = table_new(n);
    int* next = mem::new_array(int, (sz)n);
    for (int i = n - 1; i >= 0; i--)  // chains in ascending index order
    {
        long key = (long)(s[i].x * inv_b2) * mx2 + (long)(s[i].y * inv_b2);
        s[i].key = key;
        next[i] = table_get(&hm2, key, -1);
        table_set(&hm2, key, i);
    }
    double min = scale * 2;
    bool found = false;
    long[9] nx2 = { -mx2 - 1, -mx2, -mx2 + 1, -1, 0, 1, mx2 - 1, mx2, mx2 + 1 };
    for (int ip = 0; ip < n; ip++)
    {
        for (int k = 0; k < 9; k++)
        {
            for (int iq = table_get(&hm2, s[ip].key + nx2[k], -1); iq >= 0; iq = next[iq])
            {
                if (ip != iq)
                {
                    double d1 = distance(&s[ip], &s[iq]);
                    if (d1 < min)
                    {
                        min = d1;
                        *r1 = s[ip];
                        *r2 = s[iq];
                        found = true;
                    }
                }
            }
        }
    }
    mem::free(next);
    table_free(&hm2);
    return found;
}

long state = 1;

fn double coord()
{
    state = state * 48271 % 2147483647;
    return (double)(state % 100000000) / 1e6;
}

fn void main()
{
    int n = 20000;
    Point* points = mem::new_array(Point, (sz)n);
    for (int i = 0; i < n; i++)
    {
        double x = coord();
        double y = coord();
        points[i] = { x, y, 0 };
    }
    Point p1;
    Point p2;
    if (closest_pair(points, n, &p1, &p2))
    {
        io::printfn("Point 1: {X: %.6f, Y: %.6f}", p1.x, p1.y);
        io::printfn("Point 2: {X: %.6f, Y: %.6f}", p2.x, p2.y);
        io::printfn("Distance: %.10f", distance(&p1, &p2));
    }
    mem::free(points);
}
