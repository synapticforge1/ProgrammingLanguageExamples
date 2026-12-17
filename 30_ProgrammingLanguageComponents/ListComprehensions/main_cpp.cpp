// Rosetta Code: List comprehensions - https://rosettacode.org/wiki/List_comprehensions
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Triples1 is RC's first C++ solution (flat vector); Triples2 is its second (a yield callback); Triples3 is added.
#include <vector>
#include <cmath>
#include <iostream>
#include <algorithm>
#include <iterator>
#include <functional>
#include <string>

void list_comprehension( std::vector<int> & , int ) ;

void PythagoreanTriples(int limit, std::function<void(int,int,int)> yield)
{
    for (int a = 1; a < limit; ++a) {
        for (int b = a+1; b < limit; ++b) {
            for (int c = b+1; c <= limit; ++c) {
                if (a*a + b*b == c*c) {
                    yield(a, b, c);
                }
            }
        }
    }
}

void show(const char * label, const std::vector<int> & flat) {
   std::cout << label << ": [" ;
   for (size_t i = 0 ; i < flat.size( ) ; i += 3) {
      if (i) std::cout << ", " ;
      std::cout << "(" << flat[i] << ", " << flat[i+1] << ", " << flat[i+2] << ")" ;
   }
   std::cout << "]" << std::endl ;
}

int main( ) {
   std::vector<int> triangles ;
   list_comprehension( triangles , 20 ) ;
   show( "Triples1" , triangles ) ;

   std::vector<int> viaYield ;
   PythagoreanTriples(20, [&viaYield](int x, int y, int z)
   {
       viaYield.push_back(x) ; viaYield.push_back(y) ; viaYield.push_back(z) ;
   });
   show( "Triples2" , viaYield ) ;

   // Triples3: every ordered candidate triple, then a filter
   std::vector<int> filtered ;
   for (int a = 1 ; a <= 20 ; a++)
      for (int b = 1 ; b <= 20 ; b++)
         for (int c = 1 ; c <= 20 ; c++)
            if (a*a + b*b == c*c && a <= b && b <= c) {
               filtered.push_back(a) ; filtered.push_back(b) ; filtered.push_back(c) ;
            }
   show( "Triples3" , filtered ) ;
   return 0 ;
}

void list_comprehension( std::vector<int> & numbers , int upper_border ) {
   for ( int a = 1 ; a < upper_border ; a++ ) {
      for ( int b = a + 1 ; b < upper_border ; b++ ) {
	 double c = pow( a * a + b * b , 0.5 ) ; //remembering Mr. Pythagoras
	 if ( ( c * c ) < pow( upper_border , 2 ) + 1 ) {
	    if ( c == floor( c ) ) {
	       numbers.push_back( a ) ;
	       numbers.push_back( b ) ;	      
	       numbers.push_back( static_cast<int>( c ) ) ;
	    }
	 }
      }
   }
}
