#include <stdio.h>
#include <stdlib.h>

double delta_bearing(double b1, double b2) {
    return ((b2 - b1 + 540.0f) - ((int)((b2 - b1 + 540.0f) / 360.0f) * 360)) - 180.0f;
}

int main() {
    double dataSet[][2] = {
        {20, 45},
        {-45, 45},
        {-85, 90},
        {-95, 90},
        {-45, 125},
        {-45, 145},
        {29.4803, -88.6381},
        {-78.3251, -159.036},
        {-70099.74233810938, 29840.67437876723},
        {-165313.6666297357, 33693.9894517456},
        {1174.8380510598456, -154146.66490124757},
        {60175.77306795546, 42213.07192354373}
    };
    int dataSetSize = sizeof(dataSet) / sizeof(dataSet[0]);

    printf(".%19s.%19s.%9s.\n", "------- b1 -------", "------- b2 -------", "--- db ---");
    for (int i = 0; i < dataSetSize; i++) {
        printf("|%19.4f|%19.4f|%9.4f|\n", dataSet[i][0], dataSet[i][1], delta_bearing(dataSet[i][0], dataSet[i][1]));
    }

    return 0;
}


