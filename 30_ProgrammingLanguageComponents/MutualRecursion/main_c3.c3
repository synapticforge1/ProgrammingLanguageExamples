// Rosetta Code: Mutual recursion - https://rosettacode.org/wiki/Mutual_recursion
// Based on the Rosetta Code C3 solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
module rosettacode;

import std::io;

fn int f(int n)
{
  return (n == 0) ? 1 : n - m(f(n-1));
}

fn int m(int n)
{
  return (n == 0) ? 0 : n - f(m(n-1));
}

fn int main(String[] args)
{
  io::print("[");
  for(int i = 0; i < 20; i++) io::printf(i ? ", %d" : "%d", f(i));
  io::printn("]");
  io::print("[");
  for(int i = 0; i < 20; i++) io::printf(i ? ", %d" : "%d", m(i));
  io::printn("]");
  return 0;
}
