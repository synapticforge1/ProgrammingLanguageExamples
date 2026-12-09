#include <stdio.h>
#include <math.h>

#define PI 3.14159265358979323846

void Print(double angles[], int size);
double NormalizeDeg(double angle);
double NormalizeGrad(double angle);
double NormalizeMil(double angle);
double NormalizeRad(double angle);
double Normalize(double angle, double N);
double DegToGrad(double angle);
double DegToMil(double angle);
double DegToRad(double angle);
double GradToDeg(double angle);
double GradToMil(double angle);
double GradToRad(double angle);
double MilToDeg(double angle);
double MilToGrad(double angle);
double MilToRad(double angle);
double RadToDeg(double angle);
double RadToGrad(double angle);
double RadToMil(double angle);

int main() {
    double angles[] = {-2, -1, 0, 1, 2, 6.2831853, 16, 57.2957795, 359, 6399, 1000000};
    int size = sizeof(angles) / sizeof(angles[0]);
    Print(angles, size);
    return 0;
}

void Print(double angles[], int size) {
    char *names[] = { "Degrees", "Gradians", "Mils", "Radians" };
    double (*normal[])(double) = { NormalizeDeg, NormalizeGrad, NormalizeMil, NormalizeRad };
    double (*convert[4][4])(double) = {
        { NormalizeDeg, DegToGrad, DegToMil, DegToRad },
        { GradToDeg, NormalizeGrad, GradToMil, GradToRad },
        { MilToDeg, MilToGrad, NormalizeMil, MilToRad },
        { RadToDeg, RadToGrad, RadToMil, NormalizeRad }
    };
    printf("%-12s%-12s%-12s%-12s%-12s%-12s%-12s\n", "Angle", "Normalized", "Unit", "Degrees", "Gradians", "Mils", "Radians");
    for (int j = 0; j < size; j++) {
        double angle = angles[j];
        for (int i = 0; i < 4; i++) {
            double nAngle = normal[i](angle);
            printf("%-16.4f%-16.4f%-12s%-16.4f%-16.4f%-16.4f%-16.4f\n",
                   angle, nAngle, names[i],
                   convert[i][0](nAngle), convert[i][1](nAngle),
                   convert[i][2](nAngle), convert[i][3](nAngle));
        }
    }
}

double NormalizeDeg(double angle) { return Normalize(angle, 360); }
double NormalizeGrad(double angle) { return Normalize(angle, 400); }
double NormalizeMil(double angle) { return Normalize(angle, 6400); }
double NormalizeRad(double angle) { return Normalize(angle, 2 * PI); }

double Normalize(double angle, double N) {
    while (angle <= -N) angle += N;
    while (angle >= N) angle -= N;
    return angle;
}

double DegToGrad(double angle) { return angle * 10 / 9; }
double DegToMil(double angle) { return angle * 160 / 9; }
double DegToRad(double angle) { return angle * PI / 180; }
double GradToDeg(double angle) { return angle * 9 / 10; }
double GradToMil(double angle) { return angle * 16; }
double GradToRad(double angle) { return angle * PI / 200; }
double MilToDeg(double angle) { return angle * 9 / 160; }
double MilToGrad(double angle) { return angle / 16; }
double MilToRad(double angle) { return angle * PI / 3200; }
double RadToDeg(double angle) { return angle * 180 / PI; }
double RadToGrad(double angle) { return angle * 200 / PI; }
double RadToMil(double angle) { return angle * 3200 / PI; }


