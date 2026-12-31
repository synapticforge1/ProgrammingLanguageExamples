// Rosetta Code: Base64 encode data - https://rosettacode.org/wiki/Base64_encode_data
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data (the saved rsc/favicon.ico; prints a final newline). See ATTRIBUTION.md.
#include <iostream>
#include <fstream>
#include <iterator>
#include <string>
#include <vector>

typedef unsigned char u8; // named u8: with C++17 "byte" clashes with std::byte under using namespace std
using namespace std;

const unsigned m1 = 63 << 18, m2 = 63 << 12, m3 = 63 << 6;

class base64
{
public:
    base64() { char_set = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"; }
    string encode( vector<u8> v )
    {
  string res;
  unsigned d, a = 0, l = static_cast<unsigned>( v.size() );
  while( l > 2 )
  {
      d = v[a] << 16 | v[a + 1] << 8 | v[a + 2]; a += 3;
      res.append( 1, char_set.at( ( d & m1 ) >> 18 ) );
      res.append( 1, char_set.at( ( d & m2 ) >> 12 ) );
      res.append( 1, char_set.at( ( d & m3 ) >>  6 ) );
      res.append( 1, char_set.at( d & 63 ) );
      l -= 3;
  }
  if( l == 2 )
  {
      d = v[a] << 16 | v[a + 1] << 8;
      res.append( 1, char_set.at( ( d & m1 ) >> 18 ) );
      res.append( 1, char_set.at( ( d & m2 ) >> 12 ) );
      res.append( 1, char_set.at( ( d & m3 ) >>  6 ) );
      res.append( 1, '=' );
  }
  else if( l == 1 )
  {
      d = v[a] << 16;
      res.append( 1, char_set.at( ( d & m1 ) >> 18 ) );
      res.append( 1, char_set.at( ( d & m2 ) >> 12 ) );
      res.append( "==", 2 );
  }
  return res;
    }

private:
    string char_set;
};

int main( int argc, char* argv[] )
{
    base64 b;
    ifstream f( "rsc/favicon.ico", ios::binary );
    vector<u8> data( ( istreambuf_iterator<char>( f ) ), istreambuf_iterator<char>() );
    string r = b.encode( data );
    cout << r << endl;
    return 0;
}
