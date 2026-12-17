// Rosetta Code: Pragmatic directives - https://rosettacode.org/wiki/Pragmatic_directives
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to deterministic output. See ATTRIBUTION.md.
/*Almost every C program has the below line,
the #include preprocessor directive is used to
instruct the compiler which files to load before compiling the program.

All preprocessor commands begin with #
*/
#include<stdio.h>

/*The #define preprocessor directive is often used to create abbreviations for code segments*/
#define Hi printf("Hi There.\n");

/*It can be used, or misused, for rather innovative uses*/

#define start int main(){
#define end return 0;}

/*#pragma pack changes struct padding from this point until the matching pop*/
#pragma pack(push, 1)
struct Packed { char c; int i; };
#pragma pack(pop)
struct Padded { char c; int i; };

start

Hi

/*And here's the nice part, want your compiler to talk to you ?
Just use the #warning directive (a diagnostic on the compiler's stderr only)*/
#warning "Don't you have anything better to do ?"

#ifdef __STDC_VERSION__
printf("__STDC_VERSION__ is defined: %ld\n", (long)__STDC_VERSION__);
#else
printf("__STDC_VERSION__ is not defined\n");
#endif
#ifdef Hi
#undef Hi
#endif
#ifndef Hi
printf("Hi was undefined again\n");
#endif
printf("sizeof(struct Packed) = %d\n", (int)sizeof(struct Packed));
printf("sizeof(struct Padded) = %d\n", (int)sizeof(struct Padded));

end

/*Enlightened ?*/
