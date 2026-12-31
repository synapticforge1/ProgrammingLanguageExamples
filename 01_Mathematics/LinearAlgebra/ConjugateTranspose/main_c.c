// Rosetta Code: Conjugate transpose - https://rosettacode.org/wiki/Conjugate_transpose
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data and output of main_py.py. See ATTRIBUTION.md.
// Changed from the Rosetta Code code: the matrices are the three of main_py.py instead of random input; multiply() had its
// loops wrong (it never used the row and column sums), so it is now the plain triple loop; the exact != comparisons became
// comparisons within 1e-14, as main_py.py does; the printing is main_py.py's "%g%+gj" with the fields right-aligned.
#define _DEFAULT_SOURCE /* Note (Linux): with -std=c17, strdup is hidden without this */
#include<stdlib.h>
#include<stdio.h>
#include<string.h>
#include<math.h>
#include<complex.h>

#define EPS 1e-14

typedef struct
{
  int rows, cols;
  double complex **z;
} matrix;

matrix
newmatrix (int rows, int cols)
{
  int i;
  matrix b;
  b.rows = rows;
  b.cols = cols;
  b.z = malloc (rows * sizeof (double complex *));
  for (i = 0; i < rows; i++)
    b.z[i] = calloc (cols, sizeof (double complex));
  return b;
}

matrix
transpose (matrix a)
{
  int i, j;
  matrix b = newmatrix (a.cols, a.rows);

  for (i = 0; i < b.rows; i++)
    {
      for (j = 0; j < b.cols; j++)
        {
          b.z[i][j] = conj (a.z[j][i]);
        }
    }

  return b;
}

int
nearequal (double complex x, double complex y)
{
  return fabs (creal (x) - creal (y)) < EPS && fabs (cimag (x) - cimag (y)) < EPS;
}

int
isEqual (matrix a, matrix b)
{
  int i, j;
  if (a.rows != b.rows || a.cols != b.cols)
    return 0;
  for (i = 0; i < a.rows; i++)
    for (j = 0; j < a.cols; j++)
      if (!nearequal (a.z[i][j], b.z[i][j]))
        return 0;
  return 1;
}

int
isHermitian (matrix a)
{
  return isEqual (a, transpose (a));
}

matrix
multiply (matrix a, matrix b)
{
  matrix c = newmatrix (a.rows, b.cols);
  int i, j, k;

  for (i = 0; i < c.rows; i++)
    for (j = 0; j < c.cols; j++)
      for (k = 0; k < a.cols; k++)
        c.z[i][j] += a.z[i][k] * b.z[k][j];

  return c;
}

int
isNormal (matrix a)
{
  if (a.rows != a.cols)
    return 0;

  return isEqual (multiply (a, transpose (a)), multiply (transpose (a), a));
}

int
isUnitary (matrix a)
{
  matrix b, ident;
  int i, j;
  if (a.rows != a.cols)
    return 0;
  b = multiply (a, transpose (a));
  ident = newmatrix (a.rows, a.cols);
  for (i = 0; i < a.rows; i++)
    for (j = 0; j < a.cols; j++)
      ident.z[i][j] = (i == j) ? 1 : 0;
  return isEqual (b, multiply (transpose (a), a)) && isEqual (b, ident);
}

void
printm (const char *comment, matrix a)
{
  int i, j, width = 0, n;
  char *fields[8][8];
  puts (comment);
  for (i = 0; i < a.rows; i++)
    for (j = 0; j < a.cols; j++)
      {
        char buf[64];
        n = snprintf (buf, sizeof buf, "%g%+gj", creal (a.z[i][j]), cimag (a.z[i][j]));
        fields[i][j] = strdup (buf);
        if (n > width)
          width = n;
      }
  for (i = 0; i < a.rows; i++)
    {
      for (j = 0; j < a.cols; j++)
        printf ("%s%*s", j ? ", " : "", width, fields[i][j]);
      printf ("\n");
    }
}

int
main ()
{
  double x = sqrt (2.0) / 2.0;
  double d1[2][2][2] = { { {3, 0}, {2, 1} }, { {2, -1}, {1, 0} } };
  double d2[3][3][2] = { { {1, 0}, {1, 0}, {0, 0} },
                         { {0, 0}, {1, 0}, {1, 0} },
                         { {1, 0}, {0, 0}, {1, 0} } };
  double d3[3][3][2] = { { {x, 0}, {x, 0}, {0, 0} },
                         { {0, -x}, {0, x}, {0, 0} },
                         { {0, 0}, {0, 0}, {0, 1} } };
  int k, i, j;

  for (k = 0; k < 3; k++)
    {
      int n = (k == 0) ? 2 : 3;
      matrix a = newmatrix (n, n), aT;
      for (i = 0; i < n; i++)
        for (j = 0; j < n; j++)
          {
            double *e = (k == 0) ? d1[i][j] : (k == 1) ? d2[i][j] : d3[i][j];
            a.z[i][j] = e[0] + e[1] * I;
          }
      printf ("\n");
      printm ("Matrix:", a);
      aT = transpose (a);
      printm ("Its conjugate transpose:", aT);
      printf ("Hermitian? %s.\n", isHermitian (a) ? "True" : "False");
      printf ("Normal?    %s.\n", isNormal (a) ? "True" : "False");
      printf ("Unitary?   %s.\n", isUnitary (a) ? "True" : "False");
    }

  return 0;
}
