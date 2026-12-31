// Rosetta Code: Statistics/Basic - https://rosettacode.org/wiki/Statistics/Basic
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data; all ten intervals are counted and the second method is added. See ATTRIBUTION.md.
// Shared data (D29): minstd numbers (state starts at 1, state = state * 48271 mod 2147483647, number = state / 2147483647), one sequence through all five sizes.
#include <iostream>
#include <iomanip>
#include <vector>
#include <algorithm>
#include <numeric>
#include <cmath>
#include <cstdint>

double distri( ) {
   static std::uint64_t state = 1 ;
   state = state * 48271 % 2147483647 ;
   return state / 2147483647.0 ;
}

void printStars ( int number ) {
   for ( int i = 0 ; i < number ; i++ )
      std::cout << '+' ;
   std::cout << '\n' ;
}

void sample( int numberOfRandoms ) {
   std::vector<double> randoms ;
   for ( int i = 0 ; i < numberOfRandoms ; i++ )
      randoms.push_back ( distri( ) ) ;
   std::sort ( randoms.begin( ) , randoms.end( ) ) ;

   double mean = std::accumulate( randoms.begin( ) , randoms.end( ) , 0.0 ) / randoms.size( ) ;
   double sum = 0.0 ;
   for ( double num : randoms )
      sum += std::pow( num - mean , 2 ) ;
   double stddev = std::pow( sum / randoms.size( ) , 0.5 ) ;
   std::cout << "\n##\n## " << numberOfRandoms << " numbers\n##\n" ;
   std::cout << std::fixed << std::setprecision( 6 ) ;
   std::cout << "  Naive  method: sd: " << stddev << ", mean: " << mean << '\n' ;

   double sx = 0.0 , sxx = 0.0 ;
   for ( double num : randoms ) {
      sx += num ;
      sxx += num * num ;
   }
   stddev = std::sqrt( numberOfRandoms * sxx - sx * sx ) / numberOfRandoms ;
   std::cout << "  Second method: sd: " << stddev << ", mean: " << sx / numberOfRandoms << "\n\n" ;

   std::vector<int> howmany ;
   double start = 0.0 ;
   for ( int i = 0 ;  i < 10 ; i++ ) {
      double to = start + 0.1 ;
      howmany.push_back( std::count_if ( randoms.begin( ) , randoms.end( ),
	        [&start , &to] ( double c ) { return c >= start
		  && c < to ; } ) ) ;
      start += 0.1 ;
   }
   int most = *std::max_element( howmany.begin( ) , howmany.end( ) ) ;
   std::cout << std::setprecision( 1 ) ;
   for ( int i = 0 ; i < 10 ; i++ ) {
      std::cout << i / 10.0 << ": " ;
      printStars ( howmany[ i ] * 50 / most ) ; //scales the longest bar to 50 characters
   }
   std::cout << '\n' ;
}

int main( ) {
   for ( int numberOfRandoms = 10 ; numberOfRandoms <= 100000 ; numberOfRandoms *= 10 )
      sample( numberOfRandoms ) ;
   return 0 ;
}
