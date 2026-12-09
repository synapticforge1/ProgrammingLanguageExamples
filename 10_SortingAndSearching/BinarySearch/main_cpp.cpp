// Rosetta Code: Binary search - https://rosettacode.org/wiki/Binary_search
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream>

template <class T> int binsearch(const T array[], int low, int high, T value) {
    if (high < low) {
        return -1;
    }
    auto mid = (low + high) / 2;
    if (value < array[mid]) {
        return binsearch(array, low, mid - 1, value);
    } else if (value > array[mid]) {
        return binsearch(array, mid + 1, high, value);
    }
    return mid;
}

template <class T>
int binSearch(const T arr[], int len, T what) {
  int low = 0;
  int high = len - 1;
  while (low <= high) {
    int mid = (low + high) / 2;
    if (arr[mid] > what)
      high = mid - 1;
    else if (arr[mid] < what)
      low = mid + 1;
    else
      return mid;
  }
  return -1; // indicate not found
}

static void report(int x, int i) {
  if (i == -1) std::cout << x << " is not found." << std::endl;
  else std::cout << x << " is at index " << i << "." << std::endl;
}

int main()
{
  int array[] = {-31, 0, 1, 2, 2, 4, 65, 83, 99, 782};
  int len = sizeof(array)/sizeof(int);
  report(2, binSearch(array, len, 2));
  report(782, binSearch(array, len, 782));
  report(5, binsearch(array, 0, len - 1, 5));
  report(-31, binsearch(array, 0, len - 1, -31));
  return 0;
}
