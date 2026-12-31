// Rosetta Code: Find the intersection of a line with a plane - https://rosettacode.org/wiki/Find_the_intersection_of_a_line_with_a_plane
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data and output text. See ATTRIBUTION.md.
import std.stdio;
import std.format;
import std.string;

struct Vector3D {
    private real x;
    private real y;
    private real z;

    this(real x, real y, real z) {
        this.x = x;
        this.y = y;
        this.z = z;
    }

    auto opBinary(string op)(Vector3D rhs) const {
        static if (op == "+" || op == "-") {
            mixin("return Vector3D(x" ~ op ~ "rhs.x, y" ~ op ~ "rhs.y, z" ~ op ~ "rhs.z);");
        }
    }

    auto opBinary(string op : "*")(real s) const {
        return Vector3D(s*x, s*y, s*z);
    }

    auto dot(Vector3D rhs) const {
        return x*rhs.x + y*rhs.y + z*rhs.z;
    }

    // %.14g (D74), plus ".0" on a whole number, like Python's repr
    private static string fmt(real v) {
        if (v == 0) v = 0.0;
        auto s = format("%.14g", cast(double) v);
        return (s.indexOf('.') < 0 && s.indexOf('e') < 0) ? s ~ ".0" : s;
    }

    void toString(scope void delegate(const(char)[]) sink) const {
        sink("[");
        sink(fmt(x));
        sink(", ");
        sink(fmt(y));
        sink(", ");
        sink(fmt(z));
        sink("]");
    }
}

auto intersectPoint(Vector3D rayVector, Vector3D rayPoint, Vector3D planeNormal, Vector3D planePoint) {
    auto diff = rayPoint - planePoint;
    auto prod1 = diff.dot(planeNormal);
    auto prod2 = rayVector.dot(planeNormal);
    auto prod3 = prod1 / prod2;
    return rayPoint - rayVector * prod3;
}

void main() {
    auto rv = Vector3D(0.0, -1.0, -1.0);
    auto rp = Vector3D(0.0,  0.0, 10.0);
    auto pn = Vector3D(0.0,  0.0,  1.0);
    auto pp = Vector3D(0.0,  0.0,  5.0);
    auto ip = intersectPoint(rv, rp, pn, pp);
    writeln("intersection at ", ip);
}
