// Rosetta Code: Read a file line by line - https://rosettacode.org/wiki/Read_a_file_line_by_line
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <fstream>
#include <string>
#include <iostream>

int main() {
   std::string line;
   std::ifstream infile( "rsc/input.txt" ) ; // input file stream
   if ( infile ) {
      while ( getline( infile , line ) ) {
         // strip leading and trailing white space, as main_py does
         const char* ws = " \t\r\n\f\v" ;
         std::size_t first = line.find_first_not_of( ws ) ;
         std::size_t last = line.find_last_not_of( ws ) ;
         std::cout << ( first == std::string::npos ? "" : line.substr( first , last - first + 1 ) ) << '\n' ;
      }
   }
   infile.close( ) ;
   return 0 ;
}
