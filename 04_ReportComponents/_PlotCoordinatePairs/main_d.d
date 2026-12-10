// Rosetta Code: Plot coordinate pairs - https://rosettacode.org/wiki/Plot_coordinate_pairs
// Transliterated from main_c.c (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.stdio;
import std.file : write;
import std.format : format;
import std.array : appender;

immutable int[] x = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9];
// y in tenths: 2.7, 2.8, 31.4, 38.1, 58.0, 76.2, 100.5, 130.0, 149.3, 180.0
immutable int[] y10 = [27, 28, 314, 381, 580, 762, 1005, 1300, 1493, 1800];

void plot(string path)
{
    auto b = appender!string();
    b ~= "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"400\" height=\"300\" viewBox=\"0 0 400 300\">\n";
    b ~= "<rect width=\"400\" height=\"300\" fill=\"white\"/>\n";
    b ~= "<line x1=\"40\" y1=\"260\" x2=\"380\" y2=\"260\" stroke=\"black\"/>\n";
    b ~= "<line x1=\"40\" y1=\"260\" x2=\"40\" y2=\"20\" stroke=\"black\"/>\n";
    foreach (xi; x)
        b ~= format("<text x=\"%d\" y=\"276\" font-size=\"11\" text-anchor=\"middle\">%d</text>\n", 40 + 36 * xi, xi);
    for (int v = 0; v <= 200; v += 50)
        b ~= format("<text x=\"34\" y=\"%d\" font-size=\"11\" text-anchor=\"end\">%d</text>\n", 260 - v * 12 / 10 + 4, v);
    b ~= "<polyline fill=\"none\" stroke=\"blue\" points=\"";
    foreach (i, xi; x)
        b ~= format("%s%d,%d", i > 0 ? " " : "", 40 + 36 * xi, 260 - (y10[i] * 12 + 50) / 100);
    b ~= "\"/>\n";
    foreach (i, xi; x)
        b ~= format("<circle cx=\"%d\" cy=\"%d\" r=\"3\" fill=\"red\"/>\n", 40 + 36 * xi, 260 - (y10[i] * 12 + 50) / 100);
    b ~= "</svg>\n";
    write(path, b[]); // raw bytes: keep LF line endings
}

void main()
{
    plot("plot.svg");
    writefln("Wrote plot.svg with %d points", x.length);
}
