// Rosetta Code: Vector products - https://rosettacode.org/wiki/Vector_products
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md. Its vec.hpp helper (a templated std::array wrapper with OpenMP pragmas, and a syntax error in println) is replaced by a small vec3 type with the same function names (cross3, dot, triplevec3, triplesca3); the output follows main_py.py.
#include <array>
#include <cstdio>

using i32x3 = std::array<int, 3>;

static i32x3 cross3(const i32x3& a, const i32x3& b) {
    return i32x3{ a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0] };
}

static int dot(const i32x3& a, const i32x3& b) { return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]; }

static i32x3 triplevec3(const i32x3& a, const i32x3& b, const i32x3& c) { return cross3(a, cross3(b, c)); }

static int triplesca3(const i32x3& a, const i32x3& b, const i32x3& c) { return dot(a, cross3(b, c)); }

static void print_vec(const i32x3& v) { std::printf("(%d, %d, %d)", v[0], v[1], v[2]); }

int main() {
    i32x3 a = { 3, 4, 5 };
    i32x3 b = { 4, 3, 5 };
    i32x3 c = { -5, -12, -13 };

    std::printf("a = "); print_vec(a);
    std::printf(";  b = "); print_vec(b);
    std::printf(";  c = "); print_vec(c);
    std::printf("\n");
    std::printf("a . b = %d\n", dot(a, b));
    std::printf("a x b = "); print_vec(cross3(a, b)); std::printf("\n");
    std::printf("a . (b x c) = %d\n", triplesca3(a, b, c));
    std::printf("a x (b x c) = "); print_vec(triplevec3(a, b, c)); std::printf("\n");
    return 0;
}
