// Rosetta Code: Time a function - https://rosettacode.org/wiki/Time_a_function
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data (the functions of main_py.py; times go to stderr). See ATTRIBUTION.md.
#include <chrono>
#include <cmath>
#include <iostream>
#include <string>
#include <vector>


const int REPS = 10000;
volatile long sink;

void nothing() {}

int identity(int x) { return x; }

std::vector<int> qsort_list(const std::vector<int>& l) {
  if (l.size() <= 1) return l;
  std::vector<int> lt, ge;
  for (std::size_t i = 1; i < l.size(); i++) (l[i] < l[0] ? lt : ge).push_back(l[i]);
  std::vector<int> out = qsort_list(lt);
  out.push_back(l[0]);
  std::vector<int> hi = qsort_list(ge);
  out.insert(out.end(), hi.begin(), hi.end());
  return out;
}

std::vector<int> range(int n) {
  std::vector<int> v;
  for (int i = 0; i < n; i++) v.push_back(i);
  return v;
}

std::string show(const std::vector<int>& v) {
  std::string s = "[";
  for (std::size_t i = 0; i < v.size(); i++) s += (i ? ", " : "") + std::to_string(v[i]);
  return s + "]";
}

// microseconds per call of func, measured with steady_clock
template<typename f>
double measure(f func) {
  auto start = std::chrono::steady_clock::now();
  for (int r = 0; r < REPS; r++) func();
  auto end = std::chrono::steady_clock::now();
  return std::chrono::duration<double, std::micro>(end - start).count() / REPS;
}

int main() {
  std::cout << "nothing() -> none" << std::endl;
  std::cerr << "nothing() takes " << measure([]() { nothing(); }) << " microseconds per call" << std::endl;
  std::cout << "identity(1) -> " << identity(1) << std::endl;
  std::cerr << "identity(1) takes " << measure([]() { sink += identity(1); }) << " microseconds per call" << std::endl;
  std::cout << "pow(2, 30) -> " << (long long)std::pow(2.0, 30) << std::endl;
  std::cerr << "pow(2, 30) takes " << measure([]() { sink += (long)std::pow(2.0, 30); }) << " microseconds per call" << std::endl;
  for (int n = 0; n < 10; n++) {
    std::cout << "qsort(range(" << n << ")) -> " << show(qsort_list(range(n))) << std::endl;
    std::cerr << "qsort(range(" << n << ")) takes "
         << measure([n]() { sink += qsort_list(range(n)).size(); }) << " microseconds per call" << std::endl;
  }
  return 0;
}
