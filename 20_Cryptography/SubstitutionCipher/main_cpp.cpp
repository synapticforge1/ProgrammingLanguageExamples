// Rosetta Code: Substitution cipher - https://rosettacode.org/wiki/Substitution_cipher
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data (strings instead of files; the key buffer holds the plain half, then the cipher half). See ATTRIBUTION.md.
#include <iostream>
#include <string>
#include <utility>

static const std::string PRINTABLE = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ!\"#$%&'()*+,-./:;<=>?@[\\]^_`{|}~ \t\n\r\x0b\x0c";

class cipher {
public:
    cipher( std::string k ) : keyBuffer( k ) {}
    std::string encode( std::string fileBuffer ) {
        std::string outBuffer;
        size_t idx, len = keyBuffer.length() >> 1;
        for( std::string::iterator i = fileBuffer.begin(); i != fileBuffer.end(); i++ ) {
            idx = keyBuffer.find_first_of( *i );
            if( idx < len ) outBuffer.append( 1, keyBuffer.at( idx + len ) );
            else outBuffer.append( 1, *i );
        }
        return outBuffer;
    }
    std::string decode( std::string fileBuffer ) {
        std::string outBuffer;
        size_t idx, l = keyBuffer.length(), len = l >> 1;
        for( std::string::iterator i = fileBuffer.begin(); i != fileBuffer.end(); i++ ) {
            idx = keyBuffer.find_last_of( *i );
            if( idx >= len && idx < l ) outBuffer.append( 1, keyBuffer.at( idx - len ) );
            else outBuffer.append( 1, *i );
        }
        return outBuffer;
    }
private:
    std::string keyBuffer;
};

// shuffle with the minstd generator (start 1, state = state * 48271 mod 2147483647)
static std::string minstd_shuffle( std::string s ) {
    unsigned long long state = 1;
    for( size_t i = s.size() - 1; i > 0; i-- ) {
        state = state * 48271ULL % 2147483647ULL;
        size_t j = (size_t)( state % ( i + 1 ) );
        std::swap( s[i], s[j] );
    }
    return s;
}

int main() {
    std::string example_key = minstd_shuffle( PRINTABLE );
    cipher c( PRINTABLE + example_key );

    std::string original = "A simple example.";
    std::string encoded = c.encode( original );
    std::string decoded = c.decode( encoded );

    std::cout << "The original is: " << original << "\n";
    std::cout << "Encoding it with the key: " << example_key << "\n";
    std::cout << "Gives: " << encoded << "\n";
    std::cout << "Decoding it by the same key gives: " << decoded << "\n";
    return 0;
}
