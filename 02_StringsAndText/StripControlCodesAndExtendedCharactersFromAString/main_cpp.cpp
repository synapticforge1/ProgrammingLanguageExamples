// Rosetta Code: Strip control codes and extended characters from a string - https://rosettacode.org/wiki/Strip_control_codes_and_extended_characters_from_a_string
// Adapted from the Rosetta Code C++ solution (GFDL 1.3), updated for the toolchain (no Boost here: std lambdas replace Boost.Lambda; the fixed string replaces the random one). See ATTRIBUTION.md.
#include <string>
#include <iostream>
#include <algorithm>

std::string deleteControls ( std::string startstring ) {
   std::string noControls( startstring.size( ) , ' ' ) ;//creating space for
   //the standard algorithm remove_copy_if
   auto end = std::remove_copy_if( startstring.begin( ) , startstring.end( ) , noControls.begin( ) ,
	 [] ( char c ) { int i = static_cast<unsigned char>( c ) ; return i < 32 || i == 127 ; } ) ;
   noControls.erase( end , noControls.end( ) ) ;
   return noControls ;
}

std::string deleteExtended( std::string startstring ) {
   std::string noExtended ( startstring.size( ) , ' ' ) ;//same as above
   auto end = std::remove_copy_if( startstring.begin( ) , startstring.end( ) , noExtended.begin( ) ,
	 [] ( char c ) { int i = static_cast<unsigned char>( c ) ; return i > 126 || i < 32 ; } ) ;
   noExtended.erase( end , noExtended.end( ) ) ;
   return noExtended ;
}

int main( ) {
   std::string my_extended_string( "\ba\0b\n\rc\fd\xc3\x83" , 11 ) ; //U+00C3 as UTF-8 is C3 83: 11 bytes, one of them a NUL
   std::string no_controls( deleteControls( my_extended_string ) ) ;
   std::string no_extended ( deleteExtended( my_extended_string ) ) ;
   std::cout << no_controls << std::endl ;
   std::cout << no_extended << std::endl ;
   return 0 ;
}
