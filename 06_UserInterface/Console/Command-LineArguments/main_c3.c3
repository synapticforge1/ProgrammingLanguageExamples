// Rosetta Code: Command-line arguments - https://rosettacode.org/wiki/Command-line_arguments
// Based on the Rosetta Code C3 solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std::io;

fn void main(String[] args)
{
  for (int i = 1; i < args.len; i++)
  {
    io::printfn("argument #%d is %s", i - 1, args[i]);
  }
}
