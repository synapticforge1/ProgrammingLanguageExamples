// Rosetta Code: Total circles area - https://rosettacode.org/wiki/Total_circles_area
// Transliterated from main_py.py (the Rosetta Code D solution uses a different method and prints a different result, so it cannot give the shared output). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Float output follows D74: the bounding box and each area estimate are printed with %.14g (14 significant digits), plus ".0" on a whole number.
import std.stdio, std.format, std.string, std.algorithm, std.array;

struct Circle { double x, y, r; }

// %.14g, plus ".0" on a whole number (Python's repr)
string fmt(double x) {
    auto s = format("%.14g", x);
    return (s.indexOf('.') < 0 && s.indexOf('e') < 0) ? s ~ ".0" : s;
}

// Van der Corput sequence, term n in the given base
double vdc(long n, int base) {
    double v = 0.0, denom = 1.0;
    while (n > 0) {
        denom *= base;
        long rem = n % base;
        n /= base;
        v += rem / denom;
    }
    return v;
}

double[4] boundingBox(const Circle[] cs) {
    double minx = double.infinity, maxx = -double.infinity;
    double miny = double.infinity, maxy = -double.infinity;
    foreach (c; cs) {
        minx = min(minx, c.x - c.r);
        maxx = max(maxx, c.x + c.r);
        miny = min(miny, c.y - c.r);
        maxy = max(maxy, c.y + c.r);
    }
    return [minx, maxx, miny, maxy];
}

bool circleIsInCircle(Circle c1, Circle c2) {
    double dx = c2.x - c1.x;
    double dy = c2.y - c1.y;
    return dx * dx + dy * dy <= (c1.r - c2.r) * (c1.r - c2.r);
}

void removeCoveredCircles(ref Circle[] cs) {
    for (size_t i = 0; i < cs.length; i++)
        for (size_t j = cs.length - 1; j > i; j--)
            if (circleIsInCircle(cs[i], cs[j]))
                cs = cs[0 .. j] ~ cs[j + 1 .. $];
}

void main() {
    Circle[] circles = [
        Circle(1.6417233788, 1.6121789534, 0.0848270516),
        Circle(-1.4944608174, 1.2077959613, 1.1039549836),
        Circle(0.6110294452, -0.6907087527, 0.9089162485),
        Circle(0.3844862411, 0.2923344616, 0.2375743054),
        Circle(-0.2495892950, -0.3832854473, 1.0845181219),
        Circle(1.7813504266, 1.6178237031, 0.8162655711),
        Circle(-0.1985249206, -0.8343333301, 0.0538864941),
        Circle(-1.7011985145, -0.1263820964, 0.4776976918),
        Circle(-0.4319462812, 1.4104420482, 0.7886291537),
        Circle(0.2178372997, -0.9499557344, 0.0357871187),
        Circle(-0.6294854565, -1.3078893852, 0.7653357688),
        Circle(1.7952608455, 0.6281269104, 0.2727652452),
        Circle(1.4168575317, 1.0683357171, 1.1016025378),
        Circle(1.4637371396, 0.9463877418, 1.1846214562),
        Circle(-0.5263668798, 1.7315156631, 1.4428514068),
        Circle(-1.2197352481, 0.9144146579, 1.0727263474),
        Circle(-0.1389358881, 0.1092805780, 0.7350208828),
        Circle(1.5293954595, 0.0030278255, 1.2472867347),
        Circle(-0.5258728625, 1.3782633069, 1.3495508831),
        Circle(-0.1403562064, 0.2437382535, 1.3804956588),
        Circle(0.8055826339, -0.0482092025, 0.3327165165),
        Circle(-0.6311979224, 0.7184578971, 0.2491045282),
        Circle(1.4685857879, -0.8347049536, 1.3670667538),
        Circle(-0.6855727502, 1.6465021616, 1.0593087096),
        Circle(0.0152957411, 0.0638919221, 0.9771215985)
    ];
    circles.sort!((a, b) => a.r > b.r, SwapStrategy.stable);

    writeln("Originally ", circles.length, " circles");
    auto bb = boundingBox(circles);
    writeln("Bounding box: (", fmt(bb[0]), ", ", fmt(bb[1]), ", ", fmt(bb[2]), ", ", fmt(bb[3]), ")");
    removeCoveredCircles(circles);
    writeln("  down to ", circles.length, "  due to some being wholly covered by others");

    bb = boundingBox(circles);
    double minx = bb[0], maxx = bb[1], miny = bb[2], maxy = bb[3];
    Circle[] circles2;
    foreach (c; circles) circles2 ~= Circle(c.x - minx, c.y - miny, c.r * c.r);
    double scalex = maxx - minx, scaley = maxy - miny;
    long pcount = 0, inside = 0;
    string last = "";

    while (true) {
        pcount++;
        double px = vdc(pcount - 1, 2) * scalex;
        double py = vdc(pcount - 1, 3) * scaley;
        foreach (c; circles2) {
            double dx = px - c.x;
            double dy = py - c.y;
            if (dx * dx + dy * dy <= c.r) {
                inside++;
                break;
            }
        }
        if (pcount % 100000 == 0) {
            double area = (cast(double) inside / cast(double) pcount) * scalex * scaley;
            writeln(format("Points: %8d, Area estimate: ", pcount), fmt(area));
            string cur = format("%.4f", area);
            if (cur == last) break;
            last = cur;
        }
    }

    writeln("The value has settled to ", last);
}
