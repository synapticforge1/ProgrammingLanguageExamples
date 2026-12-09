// Rosetta Code: Create an HTML table - https://rosettacode.org/wiki/Create_an_HTML_table
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream>
#include <string>
#include <sstream>

// The random numbers (rand() % 10000) are replaced by one fixed table.
static const int DATA[5][3] = {
   {4821, 7305, 1962}, {9140, 2577, 6038}, {3316, 8891, 5724},
   {7059, 1483, 9276}, {2648, 6512, 3897}
};

int main( ) {
   const char chars[3] = { 'X' , 'Y' , 'Z' } ;
   std::string tabletext( "<table>\n" ) ;
   tabletext += "<tr><th></th>" ;
   for ( int i = 0 ; i < 3 ; i++ ) {
      tabletext += "<th>" ;
      tabletext += chars[i] ;
      tabletext += "</th>" ;
   }
   tabletext += "</tr>\n" ;
   for ( int row = 0 ; row < 5 ; row++ ) {
      std::ostringstream oss ;
      tabletext += "<tr><td style=\"font-weight: bold;\">" ;
      oss << row + 1 ;
      tabletext += oss.str( ) + "</td>" ;
      for ( int col = 0 ; col < 3 ; col++ ) {
         oss.str( "" ) ;
         oss << DATA[row][col] ;
         tabletext += "<td>" ;
         tabletext.append( oss.str( ) ) ;
         tabletext += "</td>" ;
      }
      tabletext += "</tr>\n" ;
   }
   tabletext += "</table>\n" ;
   std::cout << tabletext ;
   return 0 ;
}
