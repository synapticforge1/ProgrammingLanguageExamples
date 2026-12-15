// Rosetta Code: Substring/Top and tail - https://rosettacode.org/wiki/Substring/Top_and_tail
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <string.h>
#include <stdlib.h>
#include <stdio.h>

int main( int argc, char ** argv ){
  const char * words[] = { "knights", "socks", "brooms" };

  for ( int i = 0; i < 3; i++ ) {
    const char * str = words[i];
    size_t len = strlen( str );

    char * new_a = malloc( len );
    char * new_b = malloc( len );
    char * new_c = malloc( len - 1 );

    strcpy( new_a, str + 1 );
    strncpy( new_b, str, len - 1 );
    new_b[ len - 1 ] = '\0';
    strncpy( new_c, str + 1, len - 2 );
    new_c[ len - 2 ] = '\0';

    printf( "['%s', '%s', '%s']\n", new_a, new_b, new_c );

    free( new_a );
    free( new_b );
    free( new_c );
  }

  return 0;
}
