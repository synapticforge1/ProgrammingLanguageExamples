// Rosetta Code: Sort three variables - https://rosettacode.org/wiki/Sort_three_variables
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <algorithm>
#include <iostream>
#include <string>
#include <vector>

template < class T >
void sort3( T& x, T& y, T& z) {
    std::vector<T> v{x, y, z};
    std::sort(v.begin(), v.end());
    x = v[0]; y = v[1]; z = v[2];
}

template < class T >
void show(const char* label, const T& x, const T& y, const T& z) {
    std::cout << label << "x = " << x << "; y = " << y << "; z = " << z << "\n";
}

int main() {
    std::string xs, ys, zs;
    xs = "lions, tigers, and";
    ys = "bears, oh my!";
    zs = "(from the \"Wizard of OZ\")";
    show("Before: ", xs, ys, zs);
    sort3( xs, ys, zs );
    show("After:  ", xs, ys, zs);

    int xi = 77444, yi = -12, zi = 0;
    show("Before: ", xi, yi, zi);
    sort3( xi, yi, zi );
    show("After:  ", xi, yi, zi);
}
