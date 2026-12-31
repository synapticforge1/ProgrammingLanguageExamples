// Rosetta Code: Constrained random points on a circle - https://rosettacode.org/wiki/Constrained_random_points_on_a_circle
// Transliterated from main_py.py (the Rosetta Code C# solution draws to a window or uses its own random numbers, so it cannot give the shared PPM). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29, D84): points from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, index = state mod 404); writes the 31x31 grid as the plain-text PPM circle.ppm.
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;

var points = new List<(int x, int y)>();
for (int y = -15; y <= 15; y++)
    for (int x = -15; x <= 15; x++)
    {
        int r2 = x * x + y * y;
        if (r2 >= 100 && r2 <= 225) points.Add((x, y));
    }

var grid = new int[31, 31];
long state = 1;
for (int i = 0; i < 100; i++)
{
    state = state * 48271L % 2147483647L;
    var p = points[(int)(state % points.Count)];
    grid[p.y + 15, p.x + 15] = 1;
}

var lines = new List<string> { "P3", "31 31", "255" };
int count = 0;
for (int y = 0; y < 31; y++)
{
    var cells = new string[31];
    for (int x = 0; x < 31; x++)
    {
        cells[x] = grid[y, x] == 1 ? "255 0 255" : "0 0 0";
        count += grid[y, x];
    }
    lines.Add(string.Join(" ", cells));
}
File.WriteAllText("circle.ppm", string.Join("\n", lines) + "\n");
Console.WriteLine($"Wrote circle.ppm with {count} distinct points");
