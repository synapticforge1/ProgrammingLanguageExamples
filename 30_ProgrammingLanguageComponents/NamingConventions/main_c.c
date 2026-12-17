// Rosetta Code: Naming conventions - https://rosettacode.org/wiki/Naming_conventions
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to print a listing. See ATTRIBUTION.md.
// The RC page quotes the C library's names: lower case, a type letter suffix (cosf, cosl, ccos), "v" for va_list
// (vprintf), "__" and "_" prefixes for implementation names. This program follows the same style for its own names.
#include <stdio.h>

#define SOLAR_DIAMETER 1390000

typedef enum { MERCURY, VENUS, EARTH, MARS } planet_t;

static const char *planet_table[] = { "MERCURY", "VENUS", "EARTH", "MARS" };

static void solar_show_diameter(void) {
    printf("use: The diameter of the sun is approximately %d km\n", SOLAR_DIAMETER);
}

static void line(const char *kind, const char *rule) { printf("%s: %s\n", kind, rule); }

int main(void) {
    int planet_count = (int)(sizeof planet_table / sizeof planet_table[0]);
    planet_t home = EARTH;
    printf("Naming conventions: C\n");
    line("module", "lower_snake_case file names (solar_system.c, solar_system.h)");
    line("type", "snake_case with a _t suffix (planet_t); enum values UPPER_SNAKE_CASE (MERCURY)");
    line("function", "lower_snake_case with a library prefix (solar_show_diameter); type suffixes as in cosf, cosl");
    line("variable", "lower_snake_case (planet_count)");
    line("constant", "UPPER_SNAKE_CASE macros (SOLAR_DIAMETER)");
    line("private", "static at file scope (planet_table); a leading _ or __ is reserved for the implementation");
    printf("use: %d planets, home is %s\n", planet_count, planet_table[home]);
    solar_show_diameter();
    return 0;
}
