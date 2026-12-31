// Rosetta Code: Benford's law - https://rosettacode.org/wiki/Benford's_law
// Adapted from the Rosetta Code C++ solution (GFDL 1.3), updated for a plain C++23 toolchain without the CLN big-integer library. See ATTRIBUTION.md.
// The small class BigNumber (limbs of 18 decimal digits) replaces cl_I; the sequence starts 1, 1 like the other languages.
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstdlib>
#include <iomanip>
#include <iostream>
#include <map>
#include <sstream>
#include <string>
#include <utility>
#include <vector>

class BigNumber {
public :
   BigNumber ( std::uint64_t n = 0 ) : limbs { n } { }
   friend BigNumber operator+ ( const BigNumber & a , const BigNumber & b ) {
      BigNumber sum ;
      sum.limbs.clear( ) ;
      std::uint64_t carry = 0 ;
      for ( std::size_t i = 0 ; i < std::max( a.limbs.size( ) , b.limbs.size( ) ) || carry ; i++ ) {
	 std::uint64_t s = carry ;
	 if ( i < a.limbs.size( ) ) s += a.limbs[ i ] ;
	 if ( i < b.limbs.size( ) ) s += b.limbs[ i ] ;
	 sum.limbs.push_back( s % base ) ;
	 carry = s / base ;
      }
      return sum ;
   }
   friend std::ostream & operator<< ( std::ostream & os , const BigNumber & n ) {
      os << n.limbs.back( ) ;
      for ( auto it = n.limbs.rbegin( ) + 1 ; it != n.limbs.rend( ) ; ++it )
	 os << std::setw( 18 ) << std::setfill( '0' ) << *it ;
      return os ;
   }
private :
   static constexpr std::uint64_t base = 1000000000000000000 ;
   std::vector<std::uint64_t> limbs ;//lowest limb first
} ;

class NextNum {
public :
   NextNum ( BigNumber & a , BigNumber & b ) : first( a ) , second ( b ) { }
   BigNumber operator( )( ) {
      BigNumber result = first + second ;
      first = second ;
      second = result ;
      return result ;
   }
private :
   BigNumber first ;
   BigNumber second ;
} ;

void findFrequencies( const std::vector<BigNumber> & fibos , std::map<int , int> &numberfrequencies  ) {
   for ( const BigNumber & bignumber : fibos ) {
      std::ostringstream os ;
      os << bignumber ;
      int firstdigit = std::atoi( os.str( ).substr( 0 , 1 ).c_str( )) ;
      auto result = numberfrequencies.insert( std::make_pair( firstdigit , 1 ) ) ;
      if ( ! result.second )
	 numberfrequencies[ firstdigit ]++ ;
   }
}

int main( ) {
   std::vector<BigNumber> fibonaccis( 1000 ) ;
   fibonaccis[ 0 ] = 1 ;
   fibonaccis[ 1 ] = 1 ;
   BigNumber a = 1 ;
   BigNumber b = 1 ;
   std::generate_n( fibonaccis.begin( ) + 2 , 998 , NextNum( a , b ) ) ;
   std::map<int , int> frequencies ;
   findFrequencies( fibonaccis , frequencies ) ;
   std::cout << std::left << std::fixed << std::setprecision( 6 ) ;
   std::cout << std::setw( 12 ) << "digit" << std::setw( 12 ) << "actual" << std::setw( 12 ) << "expected" << '\n' ;
   for ( int i = 1 ; i < 10 ; i++ ) {
      double found = static_cast<double>( frequencies[ i ] ) / 1000 ;
      double expected = std::log10( 1 + 1 / static_cast<double>( i )) ;
      std::cout << std::setw( 12 ) << i << std::setw( 12 ) << found << std::setw( 12 ) << expected << '\n' ;
   }
   return 0 ;
}
