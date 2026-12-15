// Rosetta Code: Substring/Top and tail - https://rosettacode.org/wiki/Substring/Top_and_tail
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <string>
#include <iostream>

int main( ) {
   for ( std::string word : { "knights", "socks", "brooms" } ) {
      std::cout << "['" << word.substr( 1 ) << "', '"
                << word.substr( 0 , word.length( ) - 1 ) << "', '"
                << word.substr( 1 , word.length( ) - 2 ) << "']\n" ;
   }
   return 0 ;
}
