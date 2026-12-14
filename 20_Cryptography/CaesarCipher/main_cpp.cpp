// Rosetta Code: Caesar cipher - https://rosettacode.org/wiki/Caesar_cipher
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
/* caesar cipher */

#include <string>
#include <iostream>
#include <cctype>

int main( ) {

  using namespace std;

  // lambda functions

  auto encrypt = [&](char c, int key ) {
    char A  = ( islower(c) )? 'a': 'A';
    c = (isalpha(c))? (c - A + key) % 26 + A : c;
    return (char) c;
  };

  auto decrypt = [&](char c, int key ) {
    char A  = ( islower(c) )? 'a': 'A';
    c = (isalpha(c))? (c - A + (26 - key) ) % 26 + A : c;
    return (char) c;
  };

  // The task's own example: key 2 encrypts "HI" to "JK", key 20 encrypts it to "BC".
  for ( int k : { 2, 20 } ) {
    string hi = "HI";
    for ( auto & cp : hi)
      cp = encrypt(cp, k);
    cout << hi << endl;
  }

  string input = "The quick brown fox jumped over the lazy dogs";
  int key = 11;

  cout << input << endl;

  for ( auto & cp : input)    // use & for mutability
      cp = encrypt(cp, key);

  cout << input << endl;

  for ( auto & cp : input)
      cp = decrypt(cp, key);

  cout << input << endl;

  return 0 ;
}
