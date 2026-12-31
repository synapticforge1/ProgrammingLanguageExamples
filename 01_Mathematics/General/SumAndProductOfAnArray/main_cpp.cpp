// Rosetta Code: Sum and product of an array - https://rosettacode.org/wiki/Sum_and_product_of_an_array
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data and output. See ATTRIBUTION.md.
// (The solution's omp pragma, MSVC macro and GNU typeof are dropped: the build is plain standard C++23.)
#include <cstdlib>
#include <cstdio>
#include <cstddef>
#include <bit>
#include <array>
#include <utility>

template<typename T, size_t N, size_t N_POW2 = std::bit_ceil<size_t>(N)>
struct alignas((N == N_POW2 ? N : 1) * alignof(T)) vec : std::array<T,N>
{
};

template<typename T, size_t N, typename T_A = decltype((T)1 + (T)1), typename T_B = decltype((T)1 * (T)1)>
std::pair<T_A,T_B> sumprod(const vec<T,N>& src, T_A sum = (T_A)0, T_B prod = (T_B)1)
{
        for(size_t i = 0; i < src.size(); i++)
        {
                sum  += src[i];
                prod *= src[i];
        }

        return { sum, prod };
}

int main(int argc, char** argv)
{
        vec<int,4> arg = { { 1, 2, 3, 4 } };
        auto       dst = sumprod(arg);

        printf("%d\n", dst.first);
        printf("%d\n", dst.second);

        exit(EXIT_SUCCESS);
}
