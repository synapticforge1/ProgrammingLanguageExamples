// Rosetta Code: Verify distribution uniformity/Naive - https://rosettacode.org/wiki/Verify_distribution_uniformity/Naive
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Shared data (D29): the five-sided dice come from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, face = 1 + the whole part of state * 5 / 2147483647), one state for both runs.
#include <cmath>
#include <cstdint>
#include <map>
#include <print>

int dice5()
{
  static std::int64_t state = 1;
  state = state * 48271 % 2147483647;
  return static_cast<int>(state * 5 / 2147483647) + 1;
}

template<typename F>
 bool test_distribution(F f, int calls, double delta) // delta in percent
{
  typedef std::map<int, int> distmap;
  distmap dist;

  for (int i = 0; i < calls; ++i)
    ++dist[f()];

  int mean = calls / static_cast<int>(dist.size());
  int max_error = static_cast<int>(mean * delta / 100.0);
  std::println("Repetitions = {}, Expected = {}", calls, mean);
  std::println("Tolerance = {}%, Max Error = {}\n", delta, max_error);
  std::println("Integer   Occurrences   Error  Acceptable");

  bool good = true;

  for (distmap::iterator i = dist.begin(); i != dist.end(); ++i)
  {
    int error = std::abs(i->second - mean);
    bool acceptable = error <= max_error;
    if (!acceptable)
      good = false;
    std::println("  {}        {:5}      {:5}     {}", i->first, i->second, error, acceptable ? "Yes" : "No");
  }

  std::println("\nAcceptable overall: {}", good ? "Yes" : "No");
  return good;
}

int main()
{
  test_distribution(dice5, 1'000'000, 0.5);
  std::println("");
  test_distribution(dice5, 100'000, 0.5);
}
