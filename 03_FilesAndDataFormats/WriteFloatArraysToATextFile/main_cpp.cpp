// Rosetta Code: Write float arrays to a text file - https://rosettacode.org/wiki/Write_float_arrays_to_a_text_file
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to work in work_cpp/ (D82), with the printing of its test program kept; removal retries (Windows can briefly hold a deleted file). See ATTRIBUTION.md.
#include <algorithm>
#include <chrono>
#include <cmath>    // ::sqrt()
#include <filesystem>
#include <fstream>
#include <iomanip>  // setprecision()
#include <iostream>
#include <string>
#include <system_error>
#include <thread>
#include <vector>

namespace fs = std::filesystem;

// Windows can briefly hold a deleted file, so removal retries.
static void remove_work() {
    for (int i = 0; i < 50; i++) {
        std::error_code ec;
        fs::remove_all("work_cpp", ec);
        if (!fs::exists("work_cpp")) return;
        std::this_thread::sleep_for(std::chrono::milliseconds(20));
    }
}

template<class InputIterator, class InputIterator2>
void writedat(const char* filename,
              InputIterator xbegin, InputIterator xend,
              InputIterator2 ybegin, InputIterator2 yend,
              int xprecision=3, int yprecision=5)
{
  std::ofstream f;
  f.exceptions(std::ofstream::failbit | std::ofstream::badbit);
  f.open(filename);
  for ( ; xbegin != xend and ybegin != yend; ++xbegin, ++ybegin)
    f << std::setprecision(xprecision) << *xbegin << '\t'
      << std::setprecision(yprecision) << *ybegin << '\n';
}

int main()
{
  try {
    remove_work();
    fs::create_directory("work_cpp");

    // prepare test data
    double x[] = {1, 2, 3, 1e11};
    const size_t xsize = sizeof(x) / sizeof(*x);
    std::vector<double> y(xsize);
    std::transform(&x[0], &x[xsize], y.begin(), [](double v) { return std::sqrt(v); });  // ::sqrt is ambiguous with <cmath> overloads

    // write file using default precisions
    writedat("work_cpp/sqrt.dat", &x[0], &x[xsize], y.begin(), y.end());

    // print the result file
    {
      std::ifstream f("work_cpp/sqrt.dat");
      for (std::string line; std::getline(f, line); )
        std::cout << line << std::endl;
    }
    remove_work();
  }
  catch(std::exception& e) {
    std::cerr << "writedat: exception: '" << e.what() << "'\n";
    return 1;
  }
  return 0;
}
