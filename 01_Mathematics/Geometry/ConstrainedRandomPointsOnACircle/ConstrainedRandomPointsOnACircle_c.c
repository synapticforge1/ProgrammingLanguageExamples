#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <cairo.h>
#include <time.h>

typedef struct {
    int x;
    int y;
} Point;

int main(int argc, char *argv[]) {
    Point points[404];
    int i = 0;
    for (int y = -15; y <= 15; y++) {
        for (int x = -15; x <= 15 && i < 404; x++) {
            double c = sqrt(x * x + y * y);
            if (10 <= c && c <= 15) {
                points[i].x = x;
                points[i].y = y;
                i++;
            }
        }
    }

    cairo_surface_t *surface = cairo_image_surface_create(CAIRO_FORMAT_ARGB32, 600, 600);
    cairo_t *cr = cairo_create(surface);

    cairo_set_source_rgb(cr, 1, 0, 1); // Magenta color
    srand((unsigned int)time(NULL));
    for (int count = 0; count < 100; count++) {
        Point p = points[rand() % 404];
        cairo_arc(cr, 290 + 19 * p.x, 290 + 19 * p.y, 5, 0, 2 * M_PI);
        cairo_fill(cr);
    }

    cairo_surface_write_to_png(surface, "Constrained Random Circle_c.png");
    cairo_destroy(cr);
    cairo_surface_destroy(surface);

    // Opening the image file using system-specific calls
    // This is platform-dependent and not recommended for portable code
    system("xdg-open Constrained Random Circle_c.png");

    return 0;
}


