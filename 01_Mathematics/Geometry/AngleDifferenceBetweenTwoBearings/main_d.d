// Rosetta Code: Angle difference between two bearings - https://rosettacode.org/wiki/Angle_difference_between_two_bearings
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data and output (the table of main_py.py). See ATTRIBUTION.md.
import std.stdio;

double getDifference(double b1, double b2) {
    double r = (b2 - b1) % 360.0;
    if (r < -180.0) {
        r += 360.0;
    }
    if (r >= 180.0) {
        r -= 360.0;
    }
    return r;
}

void main() {
    double[2][] data = [
        [20.0, 45.0], [-45.0, 45.0], [-85.0, 90.0], [-95.0, 90.0], [-45.0, 125.0], [-45.0, 145.0],
        [29.4803, -88.6381], [-78.3251, -159.036],
        [-70099.74233810938, 29840.67437876723],
        [-165313.6666297357, 33693.9894517456],
        [1174.8380510598456, -154146.66490124757],
        [60175.77306795546, 42213.07192354373]];
    writeln(".-------- b1 --------.-------- b2 --------.-------- db --------.");
    foreach (d; data)
        writefln("| %19.11f| %19.11f| %19.11f|", d[0], d[1], getDifference(d[0], d[1]));
}
