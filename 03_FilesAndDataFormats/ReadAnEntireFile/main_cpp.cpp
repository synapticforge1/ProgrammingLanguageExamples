// Rosetta Code: Read entire file - https://rosettacode.org/wiki/Read_entire_file
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed for the current compiler: braces and a declaration before the if (the RC form does not compile); prints the text, not its size.
#include <iostream>
#include <fstream>
#include <string>
#include <iterator>

int main( )
{
    std::ifstream infile{"rsc/input.txt"};
    if (infile)
    {
        // construct string from iterator range
        std::string fileData{std::istreambuf_iterator<char>(infile), std::istreambuf_iterator<char>()};

        std::cout << fileData << "\n";

        // don't need to manually close the ifstream; it will release the file when it goes out of scope
        return 0;
   }
   else
   {
      std::cout << "file not found!\n";
      return 1;
   }
}
