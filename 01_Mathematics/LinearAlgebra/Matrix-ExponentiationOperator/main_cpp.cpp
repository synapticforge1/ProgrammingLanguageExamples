// Rosetta Code: Matrix-exponentiation operator - https://rosettacode.org/wiki/Matrix-exponentiation_operator
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data (integer 2x2 matrix, width-5 table). See ATTRIBUTION.md.
#include <iomanip>
#include <iostream>
using namespace std;

template<int MSize = 3, class T = long long >
class SqMx {
  typedef T Ax[MSize][MSize];
  typedef SqMx<MSize, T> Mx;

private:
  Ax a;
  SqMx() { }

public:
  SqMx(const Ax &_a) { // constructor with pre-defined array
    for (int r = 0; r < MSize; r++)
      for (int c = 0; c < MSize; c++)
        a[r][c] = _a[r][c];
  }

  static Mx identity() {
    Mx m;
    for (int r = 0; r < MSize; r++)
      for (int c = 0; c < MSize; c++)
        m.a[r][c] = (r == c ? 1 : 0);
    return m;
  }

  friend ostream &operator<<(ostream& os, const Mx &p)
  { // table: each cell right-aligned in 5 columns, one space between cells
    for (int i = 0; i < MSize; i++) {
      for (int j = 0; j < MSize; j++) {
        if (j) os << ' ';
        os << setw(5) << p.a[i][j];
      }
      os << '\n';
    }
    return os;
  }

  Mx operator*(const Mx &b) {
    Mx d;
    for (int r = 0; r < MSize; r++)
      for (int c = 0; c < MSize; c++) {
        d.a[r][c] = 0;
        for (int k = 0; k < MSize; k++)
          d.a[r][c] += a[r][k] * b.a[k][c];
      }
    return d;
  }

// C++ does not have a ** operator, instead, ^ (bitwise Xor) is used.
  Mx operator^(int n) {
    if (n < 0)
      throw "Negative exponent not implemented";

    Mx d = identity();
    for (Mx sq = *this; n > 0; sq = sq * sq, n /= 2)
      if (n % 2 != 0)
        d = d * sq;
    return d;
  } 
};

typedef SqMx<2> M2;

int main() {
  long long array[2][2] = { { 3, 2 }, { 2, 1 } };
  M2 m(array);

  for (int i = 0; i <= 10; i++)
    cout << '\n' << i << ":\n" << (m ^ i);

  return 0;
}
