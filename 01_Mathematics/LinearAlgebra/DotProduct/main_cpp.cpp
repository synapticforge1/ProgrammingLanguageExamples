// Rosetta Code: Dot product - https://rosettacode.org/wiki/Dot_product
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md. The alignment and size table the RC program also prints is left out (it depends on the platform), so only the dot product is printed.
#include <cstdlib>
#include <cstdio>
#include <numeric>
#include <array>
#include <bit>

#if defined(__clang__)
#pragma clang diagnostic ignored "-Wgnu-alignof-expression"
#endif

#ifdef _MSC_VER
#define INLINE __force_inline __flatten __declspec(nothrow) __declspec(noalias) inline
#else
#define INLINE __attribute__((always_inline)) __attribute__((flatten)) __attribute__((nothrow)) __attribute__((const)) inline
#endif

template<typename T, size_t N, size_t N_POW2 = std::bit_ceil<size_t>(N)>
struct alignas((N == N_POW2 ? N_POW2 : 1) * alignof(T)) vec : std::array<T,N>
{
};

/* n-dimensional dot/scalar product */
template<typename T, size_t N, typename T_O, size_t N_O>
INLINE T dot(const vec<T,N>& a, const vec<T_O,N_O>& b, T dst = (T)0)
{
        #pragma omp simd reduction(+:dst)
        for(size_t i = 0; i < N; i++) dst += a[i] * b[i];
        return dst;
}

int main()
{
    vec<int,3>        a = { 1,  3, -5    };
    vec<int,3>        b = { 4, -2, -1    };

    printf("%d\n", dot(a,b));

    exit(EXIT_SUCCESS);
}
