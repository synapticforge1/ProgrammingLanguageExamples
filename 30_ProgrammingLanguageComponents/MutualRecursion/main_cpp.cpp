// Rosetta Code: Mutual recursion - https://rosettacode.org/wiki/Mutual_recursion
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream>
#include <vector>
#include <iterator>

class Hofstadter
{
public:
  static int F(int n) {
    if ( n == 0 ) return 1;
    return n - M(F(n-1));
  }
  static int M(int n) {
    if ( n == 0 ) return 0;
    return n - F(M(n-1));
  }
};

using namespace std;

static void show(const vector<int>& v)
{
  cout << "[";
  for (size_t i = 0; i < v.size(); i++)
    cout << (i ? ", " : "") << v[i];
  cout << "]" << endl;
}

int main()
{
  int i;
  vector<int> ra, rb;

  for(i=0; i < 20; i++) {
    ra.push_back(Hofstadter::F(i));
    rb.push_back(Hofstadter::M(i));
  }
  show(ra);
  show(rb);
  return 0;
}
