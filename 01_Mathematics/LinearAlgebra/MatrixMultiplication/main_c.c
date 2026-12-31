// Rosetta Code: Matrix multiplication - https://rosettacode.org/wiki/Matrix_multiplication
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data and output format (the matrices and the "[%8.2f, ...]" rows of main_py.py). See ATTRIBUTION.md.
#include <stdio.h>

#define MAT_ELEM(rows,cols,r,c) (r*cols+c)

//Improve performance by assuming output matrices do not overlap with
//input matrices. If this is C++, use the __restrict extension instead
#ifdef __cplusplus
    typedef double * const __restrict MAT_OUT_t;
#else
    typedef double * const restrict MAT_OUT_t;
#endif
typedef const double * const MAT_IN_t;

static inline void mat_mult(
    const int m,
    const int n,
    const int p,
    MAT_IN_t a,
    MAT_IN_t b,
    MAT_OUT_t c)
{
    for (int row=0; row<m; row++) {
        for (int col=0; col<p; col++) {
            c[MAT_ELEM(m,p,row,col)] = 0;
            for (int i=0; i<n; i++) {
                c[MAT_ELEM(m,p,row,col)] += a[MAT_ELEM(m,n,row,i)]*b[MAT_ELEM(n,p,i,col)];
            }
        }
    }
}

static inline void mat_show(
    const int m,
    const int p,
    MAT_IN_t a)
{
    for (int row=0; row<m;row++) {
        putchar('[');
        for (int col=0; col<p;col++) {
            printf(col ? ", %8.2f" : "%8.2f", a[MAT_ELEM(m,p,row,col)]);
        }
        puts("]");
    }
}

int main(void)
{
    double a[4*3] = {-1,  1,  4,
                      6, -4,  2,
                     -3,  5,  0,
                      3,  7, -2};

    double b[3*4] = {-1,  1,  4,  8,
                      6,  9, 10,  2,
                     11, -4,  5, -3};

    double c[4*4] = {0};

    mat_mult(4,3,4,a,b,c);
    mat_show(4,4,c);
    return 0;
}
