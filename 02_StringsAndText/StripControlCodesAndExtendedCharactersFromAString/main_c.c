// Rosetta Code: Strip control codes and extended characters from a string - https://rosettacode.org/wiki/Strip_control_codes_and_extended_characters_from_a_string
// Adapted from the Rosetta Code C solution (GFDL 1.3), updated to the shared test data (one string, both results). See ATTRIBUTION.md.
#include <stdlib.h>
#include <stdio.h>
#include <string.h>

#define MAXBUF 256  /* limit */
#define STR_SZ 100  /* string size */

/* function prototypes */
int ascii (const unsigned char c);

int ascii_ext (const unsigned char c);

unsigned char* strip(unsigned char* str, const size_t n, int ext );


/* check a character
   return 1 for true
          0 for false
*/
int ascii (const unsigned char c)
{
  unsigned char min = 32;   /* <space> */
  unsigned char max = 126;  /* ~ tilde */

  if ( c>=min && c<=max ) return 1;

  return 0;
}


/* check if extended character
   return 1 for true
          0 for false
*/
int ascii_ext (const unsigned char c)
{
  unsigned char min_ext = 128;
  unsigned char max_ext = 255;

  if ( c>=min_ext && c<=max_ext )
       return 1;

  return 0;
}


/* fill buffer with only ASCII valid characters
   then rewrite string from buffer
   limit to n < MAX chars
*/

unsigned char* strip( unsigned char* str, const size_t n, int ext)
{

  unsigned char buffer[MAXBUF] = {'\0'};

  size_t i = 0;  // source index
  size_t j = 0;  // dest   index

  size_t max = (n<MAXBUF)? n : MAXBUF -1;  // limit size

  while (i < max )
    {
      if ( (ext && ascii_ext(str[i]) ) ||  (ascii(str[i]) ) )    // check
	{
	  buffer[j++] = str[i]; // assign
	}
      i++;
    }

  memset(str, '\0', max); // wipe string

  i = 0;               // reset count

  while( i < j)
    {
      str[i] = buffer[i]; // copy back
      i++;
    }

  str[j] = '\0';  // terminate properly

  return str;
}

/* try it out */
int main( int argc, char** argv)
{
  enum {ASCII=0, EXT=1}; /* enumeration makes easier reading */

  /* the shared test string, with an embedded NUL: 11 bytes (U+00C3 as UTF-8 is C3 83), so its length is passed to strip */
  unsigned char badstring[STR_SZ] = "\ba\0" "b\n\rc\fd\xc3\x83";
  unsigned char bs_2[STR_SZ]      = {'\0'};
  const size_t badlen = 11;

  unsigned char* goodstring = NULL;
  unsigned char* goodstring_ext = NULL;

  memcpy(bs_2, badstring, STR_SZ * sizeof(unsigned char)); /* copy string */

  goodstring_ext = strip( badstring, badlen, EXT); /* remove control codes only */
  fprintf(stdout, "%s\n" , goodstring_ext );

  goodstring = strip( bs_2, badlen, ASCII); /* remove all non-ascii */
  fprintf(stdout, "%s\n" , goodstring );

  return 0;
}
