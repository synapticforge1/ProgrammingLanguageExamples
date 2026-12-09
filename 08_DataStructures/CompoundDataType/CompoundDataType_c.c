#include <stdio.h>

typedef struct {
    double x;
    double y;
} Point;

int main() {
    Point p = {1.0, 2.5};
    printf("x=%f, y=%f\n", p.x, p.y);
    return 0;
}