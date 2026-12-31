// Rosetta Code: Angle difference between two bearings - https://rosettacode.org/wiki/Angle_difference_between_two_bearings
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::math;

fn double delta_bearing(double b1, double b2)
{
    double r = (b2 - b1) % 360.0;
    if (r < -180.0) return r + 360.0;
    if (r >= 180.0) return r - 360.0;
    return r;
}

fn void main()
{
    double[24] data = {
        20, 45, -45, 45, -85, 90, -95, 90, -45, 125, -45, 145,
        29.4803, -88.6381, -78.3251, -159.036,
        -70099.74233810938, 29840.67437876723,
        -165313.6666297357, 33693.9894517456,
        1174.8380510598456, -154146.66490124757,
        60175.77306795546, 42213.07192354373
    };
    io::printn(".-------- b1 --------.-------- b2 --------.-------- db --------.");
    for (int i = 0; i < 12; i++)
    {
        double b1 = data[2 * i];
        double b2 = data[2 * i + 1];
        io::printfn("| %19.11f| %19.11f| %19.11f|", b1, b2, delta_bearing(b1, b2));
    }
}
