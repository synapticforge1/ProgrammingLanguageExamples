// Rosetta Code: Topological sort - https://rosettacode.org/wiki/Topological_sort
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

const usz L = 13; // lines
const usz N = 15; // most items: 13 goals plus ieee and std

fn bool less(String a, String b)
{
    usz n = a.len < b.len ? a.len : b.len;
    for (usz i = 0; i < n; i++)
    {
        if (a[i] != b[i]) return a[i] < b[i];
    }
    return a.len < b.len;
}

// Kahn's algorithm, one dependency level at a time (each level sorted alphabetically).
// Returns false when the dependencies cannot be ordered; prints the levels when show is set.
fn bool run(bool extra, bool show)
{
    String[L] lines = {
        "des_system_lib std synopsys std_cell_lib des_system_lib dw02 dw01 ramlib ieee",
        extra ? "dw01 ieee dw01 dware gtech dw04" : "dw01 ieee dw01 dware gtech",
        "dw02 ieee dw02 dware",
        "dw03 std synopsys dware dw03 dw02 dw01 ieee gtech",
        "dw04 dw04 ieee dw01 dware gtech",
        "dw05 dw05 ieee dware",
        "dw06 dw06 ieee dware",
        "dw07 ieee dware",
        "dware ieee dware",
        "gtech ieee gtech",
        "ramlib std ieee",
        "std_cell_lib ieee std_cell_lib",
        "synopsys",
    };
    String[N] names;
    bool[N][N] dep; // dep[i][j]: item i depends on item j

    usz m = 0;
    for (usz i = 0; i < L; i++)
    {
        String line = lines[i];
        usz e = 0;
        while (e < line.len && line[e] != ' ') e++;
        names[m++] = line[:e];
    }
    for (usz i = 0; i < L; i++)
    {
        String line = lines[i];
        usz p = 0;
        while (p < line.len)
        {
            while (p < line.len && line[p] == ' ') p++;
            if (p >= line.len) break;
            usz s = p;
            while (p < line.len && line[p] != ' ') p++;
            String w = line[s:p - s];
            bool seen = false;
            for (usz j = 0; j < m; j++)
            {
                if (names[j] == w) seen = true;
            }
            if (!seen) names[m++] = w;
        }
    }
    for (usz i = 0; i < L; i++)
    {
        String line = lines[i];
        usz p = 0;
        bool first = true;
        while (p < line.len)
        {
            while (p < line.len && line[p] == ' ') p++;
            if (p >= line.len) break;
            usz s = p;
            while (p < line.len && line[p] != ' ') p++;
            if (first)
            {
                first = false;
                continue;
            }
            String w = line[s:p - s];
            for (usz j = 0; j < m; j++)
            {
                if (j != i && names[j] == w) dep[i][j] = true;
            }
        }
    }

    bool[N] done;
    usz count = 0;
    int level = 0;
    while (count < m)
    {
        bool[N] ready;
        usz nready = 0;
        for (usz i = 0; i < m; i++)
        {
            if (done[i]) continue;
            bool ok = true;
            for (usz j = 0; j < m; j++)
            {
                if (dep[i][j] && !done[j]) ok = false;
            }
            if (ok)
            {
                ready[i] = true;
                nready++;
            }
        }
        if (nready == 0) return false;
        level++;
        if (show) io::printf("%d:", level);
        for (usz k = 0; k < nready; k++)
        {
            // pick the alphabetically smallest ready name not yet printed
            usz best = N;
            for (usz i = 0; i < m; i++)
            {
                if (!ready[i]) continue;
                if (best == N || less(names[i], names[best])) best = i;
            }
            if (show) io::printf(" %s", names[best]);
            ready[best] = false;
            done[best] = true;
            count++;
        }
        if (show) io::printn("");
    }
    return true;
}

fn void main()
{
    io::printn("Compile order, one dependency level per line:");
    run(false, true);
    io::printn("\nWith dw04 added to the dependencies of dw01:");
    io::printn(run(true, false) ? "orderable" : "unorderable: dependency cycle detected");
}
