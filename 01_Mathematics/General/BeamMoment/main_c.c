// Original example from this collection (not a Rosetta Code task): Beam moment
// Existing C version from this collection (written before the 18-language conversion).
// Changed (D93): prints four beams with 6 decimals; it printed the first one in the language's default format.
// The largest bending moment of a simply supported beam of length l under an even load w: w * l * l / 8.
#include <stdio.h>

double mom(double w, double l) {
    return w * l * l / 8.0;
}

int main(void) {
    const double beams[][2] = {{100.0, 10.0}, {20.0, 6.0}, {12.5, 4.0}, {1.5, 0.5}};
    for (size_t i = 0; i < sizeof beams / sizeof beams[0]; i++) {
        double w = beams[i][0], l = beams[i][1];
        printf("w = %f, l = %f: moment = %f\n", w, l, mom(w, l));
    }
    return 0;
}
