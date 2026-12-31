// Rosetta Code: Zeckendorf number representation - https://rosettacode.org/wiki/Zeckendorf_number_representation
// Adapted from the Rosetta Code C++ solution (GFDL 1.3), updated for C++23 (literal suffix _N: names without an underscore are reserved) and the shared test data. See ATTRIBUTION.md.
// For a class N which implements Zeckendorf numbers:
// I define an increment operation ++()
// I define a comparison operation <=(other N)
// Nigel Galloway October 22nd., 2012
#include <iomanip>
#include <iostream>
#include <sstream>
#include <string>
#include <vector>
class N {
private:
  int dVal = 0, dLen;
public:
  N(char const* x = "0"){
    int i = 0, q = 1;
    for (; x[i] > 0; i++);
    for (dLen = --i/2; i >= 0; i--) {
      dVal+=(x[i]-48)*q;
      q*=2;
  }}
  const N& operator++() {
    for (int i = 0;;i++) {
      if (dLen < i) dLen = i;
      switch ((dVal >> (i*2)) & 3) {
        case 0: dVal += (1 << (i*2)); return *this;
        case 1: dVal += (1 << (i*2)); if (((dVal >> ((i+1)*2)) & 1) != 1) return *this;
        case 2: dVal &= ~(3 << (i*2));
  }}}
  bool operator<=(const N& other) const {return dVal <= other.dVal;}
  friend std::ostream& operator<<(std::ostream&, const N&);
};
N operator ""_N(char const* x) {return N(x);}
std::ostream &operator<<(std::ostream &os, const N &G) {
  const static std::string dig[] {"00","01","10"}, dig1[] {"","1","10"};
  if (G.dVal == 0) return os << "0";
  os << dig1[(G.dVal >> (G.dLen*2)) & 3];
  for (int i = G.dLen-1; i >= 0; i--) os << dig[(G.dVal >> (i*2)) & 3];
  return os;
}

// The distinct Fibonacci numbers from the first one >= n down to 1.
void printMultipliers(int n) {
  std::vector<int> fibs {1, 2};
  while (fibs.back() < n) fibs.push_back(fibs.back() + fibs[fibs.size() - 2]);
  std::cout << "Fibonacci digit multipliers: [";
  for (int i = static_cast<int>(fibs.size()) - 1; i >= 0; i--) std::cout << fibs[i] << (i ? ", " : "]\n");
}

int main(void) {
  printMultipliers(20);
  int i = 0;
  for (N G; G <= 101010_N; ++G) { // from zero to 101010_N
    std::ostringstream digits;
    digits << G;
    std::cout << std::setw(3) << i++ << ": " << std::setw(8) << digits.str() << '\n';
  }
  return 0;
}
