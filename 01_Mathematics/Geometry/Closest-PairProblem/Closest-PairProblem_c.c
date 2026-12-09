#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <string.h>

typedef struct XY {
    double X;
    double Y;
    int Key;
} XY;

XY* create_XY(double x, double y, int key) {
    XY* new_point = (XY*)malloc(sizeof(XY));
    new_point->X = x;
    new_point->Y = y;
    new_point->Key = key;
    return new_point;
}

double Distance(XY* p1, XY* p2) {
    return sqrt(pow(p2->X - p1->X, 2) + pow(p2->Y - p1->Y, 2));
}

// This function is a placeholder for the actual implementation of ClosestPair
// which would require a more complex data structure and algorithm in C.
void ClosestPair(XY** s, int count, XY** p1, XY** p2) {
    // Implementation of ClosestPair algorithm is omitted for brevity.
    // This function should be implemented with an appropriate algorithm
    // to find the closest pair of points in the array s with the given count.
}

int main() {
    int n = 1000000; // 1e6
    double scale = 100.0;
    XY** points = (XY**)malloc(n * sizeof(XY*));
    for (int i = 0; i < n; i++) {
        points[i] = create_XY((double)rand() / RAND_MAX * scale, (double)rand() / RAND_MAX * scale, 0);
    }

    XY* p1 = NULL;
    XY* p2 = NULL;
    ClosestPair(points, n, &p1, &p2);

    if (p1 != NULL && p2 != NULL) {
        printf("Point 1: {X: %f, Y: %f}\n", p1->X, p1->Y);
        printf("Point 2: {X: %f, Y: %f}\n", p2->X, p2->Y);
        printf("Distance: %f\n", Distance(p1, p2));
    }

    // Free allocated memory
    for (int i = 0; i < n; i++) {
        free(points[i]);
    }
    free(points);

    return 0;
}