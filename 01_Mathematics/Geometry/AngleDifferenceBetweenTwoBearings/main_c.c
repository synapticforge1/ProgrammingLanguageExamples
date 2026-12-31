// Rosetta Code: Angle difference between two bearings - https://rosettacode.org/wiki/Angle_difference_between_two_bearings
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data and output (the table of main_py.py). See ATTRIBUTION.md.
#include <math.h>
#include <stdio.h>

static double delta_bearing(double b1, double b2) {
    double diff = fmod(b2 - b1, 360.0);
    return (diff < -180) ? diff + 360 : ((diff >= 180) ? diff - 360 : diff);
}

int main(void) {
    double data[12][2] = {
        {20, 45}, {-45, 45}, {-85, 90}, {-95, 90}, {-45, 125}, {-45, 145},
        {29.4803, -88.6381}, {-78.3251, -159.036},
        {-70099.74233810938, 29840.67437876723},
        {-165313.6666297357, 33693.9894517456},
        {1174.8380510598456, -154146.66490124757},
        {60175.77306795546, 42213.07192354373}};
    printf(".-------- b1 --------.-------- b2 --------.-------- db --------.\n");
    for (int i = 0; i < 12; i++)
        printf("| %19.11f| %19.11f| %19.11f|\n", data[i][0], data[i][1], delta_bearing(data[i][0], data[i][1]));
    return 0;
}
