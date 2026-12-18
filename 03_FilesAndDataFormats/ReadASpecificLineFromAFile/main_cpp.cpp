// Rosetta Code: Read a specific line from a file - https://rosettacode.org/wiki/Read_a_specific_line_from_a_file
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The RC code asks for the file name and line number on stdin; here they are fixed (rsc/input.txt, line 7).
#include <string>
#include <fstream>
#include <iostream>

static std::string trim(const std::string &s) {
   const char *ws = " \t\r\n";
   size_t b = s.find_first_not_of(ws);
   if (b == std::string::npos) return "";
   return s.substr(b, s.find_last_not_of(ws) - b + 1);
}

int main( ) {
   std::string input = "rsc/input.txt" ;
   std::ifstream infile( input.c_str( ) , std::ios::in ) ;
   std::string file( input ) ;
   int linenumber = 7 ;
   int lines_read = 0 ;
   std::string line ;
   if ( infile.is_open( ) ) {
      while ( getline( infile , line ) ) {
	 lines_read++ ;
	 if ( lines_read == linenumber ) {
	    line = trim( line ) ;
	    if ( line.empty( ) )
	       std::cout << "The seventh line is empty" << std::endl ;
	    else
	       std::cout << "The seventh line is : " << line << std::endl ;
	    break ;
	 }
      }
      infile.close( ) ;
      if ( lines_read < linenumber )
	 std::cout << "There are only " << lines_read << " lines in the file" << std::endl ;
      return 0 ;
   }
   else {
      std::cout << "File 'input.txt' not found." << std::endl ;
      return 0 ;
   }
}
