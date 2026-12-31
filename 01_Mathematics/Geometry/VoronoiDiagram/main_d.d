// Rosetta Code: Voronoi diagram - https://rosettacode.org/wiki/Voronoi_diagram
// Transliterated from main_py.py (the Rosetta Code D solution draws its own anti-aliased image with floating-point distances and its own random numbers, so it cannot give the shared PPM). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29, D84): sites and colours from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, each value = state mod range, drawn as x, y, r, g, b per site); nearest site by squared integer distance, ties to the lowest index; writes the 60x60 image as the plain-text PPM voronoi.ppm.
import std.stdio;
import std.file : write;
import std.conv : to;
import std.array : appender;

enum W = 60, H = 60, N = 12;
ulong state = 1;

int nextValue(int limit)
{
    state = state * 48271UL % 2147483647UL;
    return cast(int)(state % limit);
}

void main()
{
    int[N] nx, ny, nr, ng, nb;
    foreach (i; 0 .. N)
    {
        nx[i] = nextValue(W);
        ny[i] = nextValue(H);
        nr[i] = nextValue(256);
        ng[i] = nextValue(256);
        nb[i] = nextValue(256);
    }
    auto sb = appender!string();
    sb.put("P3\n" ~ to!string(W) ~ " " ~ to!string(H) ~ "\n255\n");
    foreach (y; 0 .. H)
    {
        foreach (x; 0 .. W)
        {
            int dmin = (nx[0] - x) * (nx[0] - x) + (ny[0] - y) * (ny[0] - y);
            int j = 0;
            foreach (i; 1 .. N)
            {
                int d = (nx[i] - x) * (nx[i] - x) + (ny[i] - y) * (ny[i] - y);
                if (d < dmin)
                {
                    dmin = d;
                    j = cast(int) i;
                }
            }
            if (x > 0) sb.put(" ");
            sb.put(to!string(nr[j]) ~ " " ~ to!string(ng[j]) ~ " " ~ to!string(nb[j]));
        }
        sb.put("\n");
    }
    write("voronoi.ppm", sb.data);
    writefln("Wrote voronoi.ppm with %d sites", N);
}
