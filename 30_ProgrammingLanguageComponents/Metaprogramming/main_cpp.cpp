// Rosetta Code: Metaprogramming - https://rosettacode.org/wiki/Metaprogramming
// Transliterated from main_c.c (Rosetta Code has no C++ solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C++ keeps the preprocessor and adds template metaprogramming and constexpr: the compiler computes the values.
#include <cstdio>
#include <type_traits>

#define my_min(x, y) ((x) < (y) ? (x) : (y))
#define SHOW(e) std::printf("%s = %d\n", #e, (e))

// Template metaprogramming: the recursion is unrolled by the compiler.
template <unsigned N> struct Factorial { static constexpr unsigned long long value = N * Factorial<N - 1>::value; };
template <> struct Factorial<0> { static constexpr unsigned long long value = 1; };

constexpr int fib(int n) { return n < 2 ? n : fib(n - 1) + fib(n - 2); }

// A variadic template folds its arguments at compile time.
template <typename... T> constexpr auto sum(T... xs) { return (xs + ...); }

template <typename T> const char *kind() {
    if constexpr (std::is_integral_v<T>) return "integral";
    else if constexpr (std::is_floating_point_v<T>) return "floating point";
    else return "other";
}

int main() {
    static_assert(sizeof(int) == 4, "int is 4 bytes");
    static_assert(Factorial<10>::value == 3628800ULL, "10!");
    std::printf("Factorial<10> = %llu\n", Factorial<10>::value);
    constexpr int f20 = fib(20);
    std::printf("fib(20) = %d (constexpr)\n", f20);
    std::printf("sum(1, 2, 3, 4) = %d\n", sum(1, 2, 3, 4));
    std::printf("int is %s, double is %s, const char* is %s\n", kind<int>(), kind<double>(), kind<const char *>());
    SHOW(my_min(7, 3) * 2);
    return 0;
}
