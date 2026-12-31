// Rosetta Code: Sum of squares - https://rosettacode.org/wiki/Sum_of_squares
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream>
#include <numeric>
#include <vector>

int add_square(int prev_sum, int new_val)
{
  return prev_sum + new_val*new_val;
}

int vec_add_squares(std::vector<int>& v)
{
  return std::accumulate(v.begin(), v.end(), 0, add_square);
}

int main()
{
  int data[] = { 1, 2, 3, 4, 5 };
  std::vector<int> v;
  v.assign(data, data+5);
  std::cout << vec_add_squares(v) << std::endl;
  std::cout << std::inner_product(begin(v), end(v), begin(v), 0) << std::endl;
  // the lambda form of RC's boost::lambda version
  std::cout << std::accumulate(v.begin(), v.end(), 0, [](int a, int b) { return a + b * b; }) << std::endl;

  // for empty vectors we indeed get 0
  v.clear();
  std::cout << vec_add_squares(v) << std::endl;
  return 0;
}
