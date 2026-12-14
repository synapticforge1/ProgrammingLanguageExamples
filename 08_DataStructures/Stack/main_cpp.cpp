// Rosetta Code: Stack - https://rosettacode.org/wiki/Stack
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <deque>
#include <iostream>

template <class T, class Sequence = std::deque<T> >
class stack {
public:
  typedef typename Sequence::value_type      value_type;
  typedef typename Sequence::size_type       size_type;
  typedef          Sequence                  container_type;
  typedef typename Sequence::reference       reference;
  typedef typename Sequence::const_reference const_reference;
protected:
  Sequence seq;
public:
  stack() : seq() {}
  explicit stack(const Sequence& s0) : seq(s0) {}
  bool empty() const { return seq.empty(); }
  size_type size() const { return seq.size(); }
  reference top() { return seq.back(); }
  const_reference top() const { return seq.back(); }
  void push(const value_type& x) { seq.push_back(x); }
  void pop() { seq.pop_back(); }
};

int main() {
  stack<int> s;
  std::cout << "empty: " << (s.empty() ? "true" : "false") << "\n";
  for (int i = 1; i <= 3; i++) {
    s.push(i);
    std::cout << "push " << i << "\n";
  }
  std::cout << "empty: " << (s.empty() ? "true" : "false") << "\n";
  while (!s.empty()) {
    std::cout << "pop " << s.top() << "\n";
    s.pop();
  }
  std::cout << "empty: " << (s.empty() ? "true" : "false") << "\n";
  return 0;
}
