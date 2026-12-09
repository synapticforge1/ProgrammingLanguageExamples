#include <stdio.h>
#include <stdlib.h>
#include <math.h>

typedef struct {
    double x;
    double y;
} Pt;

typedef struct {
    double x;
    double y;
    double r;
} Circle;

Circle* circles_from_p1p2r(Pt p1, Pt p2, double r) {
    if (r == 0.0) {
        fprintf(stderr, "radius of zero\n");
        exit(EXIT_FAILURE);
    }
    
    double x1 = p1.x, y1 = p1.y;
    double x2 = p2.x, y2 = p2.y;
    
    if (x1 == x2 && y1 == y2) {
        fprintf(stderr, "coincident points gives infinite number of Circles\n");
        exit(EXIT_FAILURE);
    }
    
    double dx = x2 - x1;
    double dy = y2 - y1;
    
    double q = sqrt(dx*dx + dy*dy);
    if (q > 2.0*r) {
        fprintf(stderr, "separation of points > diameter\n");
        exit(EXIT_FAILURE);
    }
    
    double x3 = (x1 + x2) / 2;
    double y3 = (y1 + y2) / 2;
    
    double d = sqrt(r*r - (q/2)*(q/2));
    
    Circle *circles = (Circle*)malloc(2 * sizeof(Circle));
    
    circles[0].x = x3 - d*dy/q;
    circles[0].y = y3 + d*dx/q;
    circles[0].r = fabs(r);
    
    circles[1].x = x3 + d*dy/q;
    circles[1].y = y3 - d*dx/q;
    circles[1].r = fabs(r);
    
    return circles;
}

int main() {
    Pt points[] = {{0.1234, 0.9876}, {0.8765, 0.2345}, {0.0000, 2.0000}, {0.0000, 0.0000}};
    double radii[] = {2.0, 1.0, 2.0, 0.5, 0.0};
    int num_cases = sizeof(radii) / sizeof(radii[0]);
    
    for (int i = 0; i < num_cases; i += 2) {
        Pt p1 = points[i];
        Pt p2 = points[i + 1];
        double r = radii[i / 2];
        
        printf("Through points:\n  (%f, %f),\n  (%f, %f)\n  and radius %f\nYou can construct the following circles:\n",
               p1.x, p1.y, p2.x, p2.y, r);
        
        Circle *circles = circles_from_p1p2r(p1, p2, r);
        if (circles != NULL) {
            printf("  Circle 1: Center = (%f, %f), Radius = %f\n", circles[0].x, circles[0].y, circles[0].r);
            printf("  Circle 2: Center = (%f, %f), Radius = %f\n", circles[1].x, circles[1].y, circles[1].r);
            free(circles);
        }
    }
    
    return 0;
}