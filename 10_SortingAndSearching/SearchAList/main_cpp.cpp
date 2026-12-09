// Rosetta Code: Search a list - https://rosettacode.org/wiki/Search_a_list
// Adapted from the Rosetta Code C++ solution (GFDL 1.3), updated for C++23 (throw() specifications are removed; std::begin/end/size replace the RC helpers). See ATTRIBUTION.md.
#include <string>
#include <algorithm>
#include <iterator>
#include <cstddef>
#include <exception>
#include <iostream>

// an exception to throw (actually, throwing an exception in this case is generally considered bad style, but it's part of the task)
class not_found: public std::exception
{
public:
  not_found(std::string const& s): text(s + " is not in haystack") {}
  char const* what() const noexcept { return text.c_str(); }
  ~not_found() noexcept {}
private:
  std::string text;
};

// needle search function, C-style interface version using standard library
std::size_t get_index(std::string* haystack, int haystack_size, std::string needle)
{
  std::size_t index = std::find(haystack, haystack+haystack_size, needle) - haystack;
  if (index == haystack_size)
    throw not_found(needle);
  else
    return index;
}

// needle search function, completely generic style, needs forward iterators
// (works with any container, but inefficient if not random-access-iterator)
template<typename FwdIter>
 typename std::iterator_traits<FwdIter>::difference_type fwd_get_index(FwdIter first, FwdIter last, std::string needle)
{
  FwdIter elem = std::find(first, last, needle);
  if (elem == last)
    throw not_found(needle);
  else
    return std::distance(first, elem);
}

// needle search function, implemented directly, needs only input iterator, works efficiently with all sequences
template<typename InIter>
 typename std::iterator_traits<InIter>::difference_type generic_get_index(InIter first, InIter last, std::string needle)
{
  typename std::iterator_traits<InIter>::difference_type index = 0;
  while (first != last && *first != needle)
  {
    ++index;
    ++first;
  }
  if (first == last)
    throw not_found(needle);
  else
    return index;
}

// ----------------------------------------------------------------------------------------------------------------------------------

// a sample haystack (content copied from Haskell example)
std::string haystack[] = { "Zig", "Zag", "Wally", "Ronald", "Bush", "Krusty", "Charlie", "Bush", "Bozo" };

// (the RC begin/end/size helpers are in C++17 std, and clash with it via ADL)

// test function searching a given needle with each of the methods; all three must agree
void test(std::string const& needle)
{
  try
  {
    std::size_t a = get_index(haystack, std::size(haystack), needle);
    std::size_t b = fwd_get_index(std::begin(haystack), std::end(haystack), needle);
    std::size_t c = generic_get_index(std::begin(haystack), std::end(haystack), needle);
    if (a != b || b != c) std::cout << "methods disagree\n";
    std::cout << c << " " << needle << "\n";
  }
  catch(std::exception& exc) // better catch standard exceptions as well; me might e.g. run out of memory
  {
    std::cout << exc.what() << "\n";
  }
}

int main()
{
  test("Washington");
  test("Bush");
}
