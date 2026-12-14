// Rosetta Code: Create a two-dimensional array at runtime - https://rosettacode.org/wiki/Create_a_two-dimensional_array_at_runtime
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream>
#include <vector>

int main()
{
  // dimensions (fixed instead of read from std::cin)
  int dim1 = 4, dim2 = 5;

  // create array
  std::vector<std::vector<int> > array(dim1, std::vector<int>(dim2));

  // write elements
  for (int i = 0; i < dim1; ++i)
    for (int j = 0; j < dim2; ++j)
      array[i][j] = 1 + i + j;

  // output elements
  for (int i = 0; i < dim1; ++i) {
    std::cout << "[ ";
    for (int j = 0; j < dim2; ++j)
      std::cout << (j ? ", " : "") << array[i][j];
    std::cout << " ]\n";
  }

  // the array is automatically freed at the end of main()
  return 0;
}
