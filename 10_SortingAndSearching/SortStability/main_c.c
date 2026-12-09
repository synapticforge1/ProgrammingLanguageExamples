// Rosetta Code: Sort stability - https://rosettacode.org/wiki/Sort_stability
// Transliterated from main_c.c (Rosetta Code has no C solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <stdio.h>
#include <string.h>
#include <stdlib.h>

/* qsort is not guaranteed to be stable, so each record carries its original
   position and the comparators break ties with it, which makes the sort stable. */
typedef struct {
    char *country;
    char *city;
    int pos;
} CountryCity;

int compareByCity(const void *a, const void *b) {
    const CountryCity *cityA = (const CountryCity *)a;
    const CountryCity *cityB = (const CountryCity *)b;
    int c = strcmp(cityA->city, cityB->city);
    return c ? c : cityA->pos - cityB->pos;
}

int compareByCountry(const void *a, const void *b) {
    const CountryCity *countryA = (const CountryCity *)a;
    const CountryCity *countryB = (const CountryCity *)b;
    int c = strcmp(countryA->country, countryB->country);
    return c ? c : countryA->pos - countryB->pos;
}

int main() {
    CountryCity country_city[] = {
        {"UK", "London", 0},
        {"US", "New York", 1},
        {"US", "Birmingham", 2},
        {"UK", "Birmingham", 3},
    };
    int length = sizeof(country_city) / sizeof(country_city[0]);

    CountryCity city_sorted[length];
    memcpy(city_sorted, country_city, sizeof(country_city));
    qsort(city_sorted, length, sizeof(CountryCity), compareByCity);

    CountryCity country_sorted[length];
    memcpy(country_sorted, country_city, sizeof(country_city));
    qsort(country_sorted, length, sizeof(CountryCity), compareByCountry);

    printf("Original:\n");
    for (int i = 0; i < length; i++) {
        printf("%s %s\n", country_city[i].country, country_city[i].city);
    }

    printf("\nWhen sorted by city:\n");
    for (int i = 0; i < length; i++) {
        printf("%s %s\n", city_sorted[i].country, city_sorted[i].city);
    }

    printf("\nWhen sorted by country:\n");
    for (int i = 0; i < length; i++) {
        printf("%s %s\n", country_sorted[i].country, country_sorted[i].city);
    }

    return 0;
}
