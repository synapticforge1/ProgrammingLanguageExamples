// Rosetta Code: Statistics/Normal distribution - https://rosettacode.org/wiki/Statistics/Normal_distribution
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data (its integer mean and stddev are now computed from the values). See ATTRIBUTION.md.
// Shared data (D29): uniform values u = state / 2147483647 from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647).
// Box-Muller: each pair u1, u2 gives mean + r * cos(2 pi u2), then mean + r * sin(2 pi u2), with r = stddev * sqrt(-2 ln u1).
// Nine decimals (D74): later ones depend on the order of the additions and on the math library.
// Native support: std::normal_distribution in <random>, with a generator such as std::mt19937.
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <iomanip>
#include <iostream>
#include <map>
#include <numbers>
#include <vector>

// Note (C++, libstdc++ and libc++): the standard does not fix the algorithm of std::normal_distribution, which the Rosetta Code
// solution uses: from one seed the two libraries give their values in a different order. So the values are made here.
class NormalDistribution {
public:
   NormalDistribution( double mean , double stddev ) : mean( mean ) , stddev( stddev ) { }

   double operator( )( ) {
      if ( hasSaved ) {
	 hasSaved = false ;
	 return saved ;
      }
      double r = stddev * std::sqrt( -2.0 * std::log( uniform( ) ) ) ;
      double angle = 2.0 * std::numbers::pi * uniform( ) ;
      saved = mean + r * std::sin( angle ) ;
      hasSaved = true ;
      return mean + r * std::cos( angle ) ;
   }

private:
   double uniform( ) { // never 0
      state = state * 48271 % 2147483647 ;
      return state / 2147483647.0 ;
   }

   double mean , stddev ;
   std::uint64_t state = 1 ;
   double saved = 0.0 ;
   bool hasSaved = false ;
} ;

int main( ) {
   const int size = 100000 ;
   const int binCount = 50 ;
   NormalDistribution normDistri ( 50 , 4 ) ;
   std::vector<double> data ;
   std::map<int , int> normalFreq ;
   double sum = 0.0 ; //holds the sum of the randomly created numbers
   double squares = 0.0 ;
   for ( int i = 0 ; i < size ; i++ )
      data.push_back( normDistri( ) ) ;
   for ( double value : data )
      sum += value ;
   double mean = sum / size ;
   for ( double value : data )
      squares += ( value - mean ) * ( value - mean ) ;
   double stddev = std::sqrt( squares / size ) ;
   auto [ min , max ] = std::ranges::minmax( data ) ;
   std::cout << std::fixed << std::setprecision( 9 ) ;
   std::cout << "Sample mean = " << mean << "; Stddev = " << stddev ;
   std::cout << "; max = " << max << "; min = " << min << " for " << size << " values\n" ;

   double binWidth = ( max - min ) / binCount ;
   for ( int i = 0 ; i < binCount ; i++ )
      normalFreq[ i ] = 0 ; // so that an empty bin is printed too
   for ( double value : data ) // the largest value lies on the last edge
      ++normalFreq[ std::min( static_cast<int>( ( value - min ) / binWidth ) , binCount - 1 ) ] ;
   std::cout << "Histogram data:\n" << std::setprecision( 2 ) ;
   for ( auto MapIt : normalFreq ) {
      double start = min + MapIt.first * binWidth ;
      std::cout << "Bin " << MapIt.first + 1 << ": [" << start << ", " << start + binWidth
	 << "] Count: " << MapIt.second << '\n' ;
   }
   return 0 ;
}
