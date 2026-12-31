// Rosetta Code: Voronoi diagram - https://rosettacode.org/wiki/Voronoi_diagram
// Transliterated from main_py.py (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29, D84): sites and colours from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, each value = state mod range, drawn as x, y, r, g, b per site); nearest site by squared integer distance, ties to the lowest index; writes the 60x60 image as the plain-text PPM voronoi.ppm.
using System;
using System.IO;
using System.Text;

const int W = 60, H = 60, N = 12;
long state = 1;

int NextValue(int limit)
{
    state = state * 48271L % 2147483647L;
    return (int)(state % limit);
}

var nx = new int[N];
var ny = new int[N];
var nr = new int[N];
var ng = new int[N];
var nb = new int[N];
for (int i = 0; i < N; i++)
{
    nx[i] = NextValue(W);
    ny[i] = NextValue(H);
    nr[i] = NextValue(256);
    ng[i] = NextValue(256);
    nb[i] = NextValue(256);
}

var sb = new StringBuilder();
sb.Append($"P3\n{W} {H}\n255\n");
for (int y = 0; y < H; y++)
{
    for (int x = 0; x < W; x++)
    {
        int dmin = (nx[0] - x) * (nx[0] - x) + (ny[0] - y) * (ny[0] - y);
        int j = 0;
        for (int i = 1; i < N; i++)
        {
            int d = (nx[i] - x) * (nx[i] - x) + (ny[i] - y) * (ny[i] - y);
            if (d < dmin) { dmin = d; j = i; }
        }
        if (x > 0) sb.Append(' ');
        sb.Append($"{nr[j]} {ng[j]} {nb[j]}");
    }
    sb.Append('\n');
}
File.WriteAllText("voronoi.ppm", sb.ToString(), new UTF8Encoding(false));
Console.WriteLine($"Wrote voronoi.ppm with {N} sites");
