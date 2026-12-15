// Rosetta Code: String prepend - https://rosettacode.org/wiki/String_prepend
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <vector>
#include <numeric>
#include <string>
#include <iostream>

int main() {
   std::vector<std::string> myStrings { "0" , "12345678" } ;
   std::string prepended = std::accumulate( myStrings.begin( ) , 
	 myStrings.end( ) , std::string( "" ) , []( std::string a , 
	    std::string b ) { return a + b ; } ) ;
   std::cout << prepended << std::endl ;
   return 0 ;
}
