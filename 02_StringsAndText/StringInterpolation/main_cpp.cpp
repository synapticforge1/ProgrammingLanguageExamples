// Rosetta Code: String interpolation (included) - https://rosettacode.org/wiki/String_interpolation_(included)
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <string>
#include <iostream>

int main( ) {
   std::string original( "Mary had a X lamb." ) , toBeReplaced( "X" ) ,
      replacement ( "little" ) ;
   std::string newString = original.replace( original.find( "X" ) ,
	 toBeReplaced.length( ) , replacement ) ;
   std::cout << newString << "\n" ;
   return 0 ;
}
