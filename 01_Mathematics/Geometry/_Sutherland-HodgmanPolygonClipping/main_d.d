// Rosetta Code: Sutherland-Hodgman polygon clipping - https://rosettacode.org/wiki/Sutherland-Hodgman_polygon_clipping
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data and output: it prints the vertices (each value rounded to 14 significant digits with %.14g, D74) and writes plot.svg instead of an EPS file (D16). See ATTRIBUTION.md.
import std.stdio, std.array, std.range, std.typecons, std.algorithm, std.format, std.string, std.math, std.file;

struct Vec2 { // To be replaced with Phobos code.
    double x, y;

    Vec2 opBinary(string op="-")(in Vec2 other)
    const pure nothrow @safe @nogc {
        return Vec2(this.x - other.x, this.y - other.y);
    }

    typeof(x) cross(in Vec2 other) const pure nothrow @safe @nogc {
        return this.x * other.y - this.y * other.x;
    }
}

immutable(Vec2)[] clip(in Vec2[] subjectPolygon, in Vec2[] clipPolygon)
pure /*nothrow*/ @safe in {
    assert(subjectPolygon.length > 1);
    assert(clipPolygon.length > 1);
    // Probably clipPolygon needs to be convex and probably
    // its vertices need to be listed in a direction.
} out(result) {
    assert(result.length > 1);
} do {
    alias Edge = Tuple!(Vec2,"p", Vec2,"q");

    static enum isInside = (in Vec2 p, in Edge cle)
    pure nothrow @safe @nogc =>
        (cle.q.x - cle.p.x) * (p.y - cle.p.y) >
        (cle.q.y - cle.p.y) * (p.x - cle.p.x);

    static Vec2 intersection(in Edge se, in Edge cle)
    pure nothrow @safe @nogc {
        immutable dc = cle.p - cle.q;
        immutable dp = se.p - se.q;
        immutable n1 = cle.p.cross(cle.q);
        immutable n2 = se.p.cross(se.q);
        immutable n3 = 1.0 / dc.cross(dp);
        return Vec2((n1 * dp.x - n2 * dc.x) * n3,
                    (n1 * dp.y - n2 * dc.y) * n3);
    }

    // How much slower is this compared to lower-level code?
    static enum edges = (in Vec2[] poly) pure nothrow @safe @nogc =>
        // poly[$ - 1 .. $].chain(poly).zip!Edge(poly);
        poly[$ - 1 .. $].chain(poly).zip(poly).map!Edge;

    immutable(Vec2)[] result = subjectPolygon.idup; // Not nothrow.

    foreach (immutable clipEdge; edges(clipPolygon)) {
        immutable inputList = result;
        result.destroy;
        foreach (immutable inEdge; edges(inputList)) {
            if (isInside(inEdge.q, clipEdge)) {
                if (!isInside(inEdge.p, clipEdge))
                    result ~= intersection(inEdge, clipEdge);
                result ~= inEdge.q;
            } else if (isInside(inEdge.p, clipEdge))
                result ~= intersection(inEdge, clipEdge);
        }
    }

    return result;
}

// %.14g, plus ".0" on a whole number (Python's repr)
string fmt(double x) {
    auto s = format("%.14g", x);
    return (s.indexOf('.') < 0 && s.indexOf('e') < 0) ? s ~ ".0" : s;
}

// hundredths as an integer, so every language writes the same text: 116.67
string svgPath(in Vec2[] pts) {
    string s;
    foreach (i, p; pts) {
        long x = cast(long) floor(p.x * 100 + 0.5), y = cast(long) floor(p.y * 100 + 0.5);
        s ~= format("%s %d.%02d %d.%02d ", i == 0 ? "M" : "L", x / 100, x % 100, y / 100, y % 100);
    }
    return s ~ "Z";
}

void main() {
    alias V = Vec2;
    immutable subjectPolygon = [V(50, 150), V(200, 50), V(350, 150),
                                V(350, 300), V(250, 300), V(200, 250),
                                V(150, 350), V(100, 250), V(100, 200)];
    immutable clippingPolygon = [V(100, 100), V(300, 100),
                                 V(300, 300), V(100, 300)];
    immutable clipped = subjectPolygon.clip(clippingPolygon);
    writeln("Clipped polygon:");
    foreach (p; clipped)
        writeln("(", fmt(p.x), ", ", fmt(p.y), ")");
    string svg = "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"400\" height=\"400\" viewBox=\"0 0 400 400\">\n"
        ~ "<rect width=\"400\" height=\"400\" fill=\"white\"/>\n"
        ~ "<path d=\"" ~ svgPath(subjectPolygon) ~ "\" fill=\"none\" stroke=\"blue\" stroke-width=\"2\"/>\n"
        ~ "<path d=\"" ~ svgPath(clippingPolygon) ~ "\" fill=\"none\" stroke=\"red\" stroke-width=\"2\"/>\n"
        ~ "<path d=\"" ~ svgPath(clipped) ~ "\" fill=\"green\" fill-opacity=\"0.4\" stroke=\"green\" stroke-width=\"1\"/>\n"
        ~ "</svg>\n";
    std.file.write("plot.svg", svg);
    writeln("Wrote plot.svg");
}
