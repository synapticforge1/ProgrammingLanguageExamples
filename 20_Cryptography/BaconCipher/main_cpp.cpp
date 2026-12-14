// Rosetta Code: Bacon cipher - https://rosettacode.org/wiki/Bacon_cipher
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The page's 24-letter alphabet (i=j, u=v) is replaced by 26 letters counted in binary plus the space code
// 11100, so the plaintext decodes exactly; the page's second cipher (cipherII) and its test text are dropped.
#include <iostream>
#include <algorithm>
#include <vector>
#include <bitset>
#include <string>

class bacon {
public:
    bacon() {
        for( int x = 0; x < 26; x++ )
            bAlphabet.push_back( std::bitset<5>( x ).to_string() );
        bAlphabet.push_back( "11100" ); // ' ' denotes any non-letter
    }
    std::string encode( std::string txt ) {
        std::string r;
        for( std::string::iterator i = txt.begin(); i != txt.end(); i++ ) {
            int z = tolower( *i );
            if( z < 'a' || z > 'z' ) r.append( bAlphabet.back() );
            else r.append( bAlphabet.at( z - 'a' ) );
        }
        return r;
    }
    std::string decode( std::string txt ) {
        size_t len = txt.length();
        while( len % 5 != 0 ) len--;
        if( len != txt.length() ) txt = txt.substr( 0, len );
        std::string r;
        for( size_t i = 0; i < len; i += 5 ) {
            size_t k = std::distance( bAlphabet.begin(), std::find( bAlphabet.begin(), bAlphabet.end(), txt.substr( i, 5 ) ) );
            r.append( 1, k == 26 ? ' ' : (char)( 'a' + k ) );
        }
        return r;
    }
private:
    std::vector<std::string> bAlphabet;
};

class cipherI {
public:
    std::string encode( std::string txt, std::string d ) {
        txt = b.encode( txt );
        std::string e;
        size_t r = 0;
        char t;
        for( std::string::iterator i = txt.begin(); i != txt.end(); i++ ) {
            t = d.at( r );
            while( t < 'a' || t > 'z' ) {
                e.append( 1, t );
                r++;
                t = d.at( r );
            }
            r++;
            e.append( 1, *i == '1' ? t - 32 : t );
        }
        return e;
    }
    std::string decode( std::string txt ) {
        std::string h;
        for( std::string::iterator i = txt.begin(); i != txt.end(); i++ ) {
            if( *i < 'a' && ( *i < 'A' || *i > 'Z' ) || *i > 'z' ) continue;
            h.append( 1, *i & 32 ? '0' : '1' );
        }
        return b.decode( h );
    }
private:
    bacon b;
};

int main( int argc, char* argv[] ) {
    cipherI c1;
    std::string s = "the quick brown fox jumps over the lazy dog";
    std::string message = "bacon's cipher is a method of steganography created by francis bacon. "
        "this task is to implement a program for encryption and decryption of "
        "plaintext using the simple alphabet of the baconian cipher or some "
        "other kind of representation of this alphabet (make anything signify anything). "
        "the baconian alphabet may optionally be extended to encode all lower "
        "case characters individually and/or adding a few punctuation characters "
        "such as the space.";
    std::string h1 = c1.encode( s, message );
    std::cout << "Cipher text ->\n" << h1 << "\n\nHidden text ->\n" << c1.decode( h1 ) << std::endl;
    return 0;
}
