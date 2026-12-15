/* Rosetta Code: String case - https://rosettacode.org/wiki/String_case */
/* Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md. */
/* Demonstrate toupper and tolower for
   standard C strings.
   This does not work for multibyte character sets. */
#include <ctype.h>
#include <stdio.h>
#include <string.h>

/* upper-cases s in place */
void str_toupper(char *s)
{
    while(*s)
    {
        *s=toupper((unsigned char)*s);
        s++;
    }
}


/* lower-cases s in place */
void str_tolower(char *s)
{
    while(*s)
    {
        *s=tolower((unsigned char)*s);
        s++;
    }
}

/* swaps the case of every letter in place */
void str_swapcase(char *s)
{
    for(; *s; s++)
        *s = isupper((unsigned char)*s) ? tolower((unsigned char)*s) : toupper((unsigned char)*s);
}

/* first letter upper, the rest lower */
void str_capitalize(char *s)
{
    if(*s)
    {
        str_tolower(s + 1);
        *s = toupper((unsigned char)*s);
    }
}

/* like Python's str.title(): a letter after a non-letter starts a word */
void str_title(char *s)
{
    int prev_alpha = 0;
    for(; *s; s++)
    {
        int a = isalpha((unsigned char)*s);
        if(a)
            *s = prev_alpha ? tolower((unsigned char)*s) : toupper((unsigned char)*s);
        prev_alpha = a;
    }
}

/* like Python's string.capwords(): capitalize each space-separated word */
void str_capwords(char *s)
{
    int start = 1;
    for(; *s; s++)
    {
        if(*s == ' ')
            start = 1;
        else if(start)
        {
            *s = toupper((unsigned char)*s);
            start = 0;
        }
        else
            *s = tolower((unsigned char)*s);
    }
}

int main(int argc, char *argv[])
{
    char t[255];
    strcpy(t, "alphaBETA");
    str_toupper(t);
    printf("%s\n", t);
    strcpy(t, "alphaBETA");
    str_tolower(t);
    printf("%s\n", t);
    strcpy(t, "alphaBETA");
    str_swapcase(t);
    printf("%s\n", t);
    strcpy(t, "fOo bAR");
    str_capitalize(t);
    printf("%s\n", t);
    strcpy(t, "fOo bAR");
    str_title(t);
    printf("%s\n", t);
    strcpy(t, "fOo bAR");
    str_capwords(t);
    printf("%s\n", t);
    strcpy(t, "foo's bar");
    str_title(t);
    printf("%s\n", t);
    strcpy(t, "foo's bar");
    str_capwords(t);
    printf("%s\n", t);
    return 0;
}
