// Rosetta Code: Sort an array of composite structures - https://rosettacode.org/wiki/Sort_an_array_of_composite_structures
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

typedef struct twoStringsStruct {
    char * key, *value;
} sTwoStrings;
 
int ord( char v )
{
    static char *dgts = "012345679";
    char *cp;
    for (cp=dgts; v != *cp; cp++);
    return (cp-dgts);
}

int cmprStrgs(const sTwoStrings *s1,const sTwoStrings *s2)
{
    char *p1 = s1->key; 
    char *p2 = s2->key;
    char *mrk1, *mrk2;
    while ((tolower(*p1) == tolower(*p2)) && *p1) { p1++; p2++;}
    if (isdigit(*p1) && isdigit(*p2)) {
        long v1, v2;
        if ((*p1 == '0') ||(*p2 == '0')) {
            while (p1 > s1->key) {
                p1--; p2--;
                if (*p1 != '0') break;
            }
            if (!isdigit(*p1)) {
                p1++; p2++;
            }
        }
        mrk1 = p1; mrk2 = p2;
        v1 = 0;
        while(isdigit(*p1)) {
            v1 = 10*v1+ord(*p1);
            p1++;
        }
        v2 = 0;
        while(isdigit(*p2)) {
            v2 = 10*v2+ord(*p2);
            p2++;
        }
        if (v1 == v2) 
           return(p2-mrk2)-(p1-mrk1);
        return v1 - v2;
    }
    if (tolower(*p1) != tolower(*p2))
       return (tolower(*p1) - tolower(*p2));
    for(p1=s1->key, p2=s2->key; (*p1 == *p2) && *p1; p1++, p2++);
    return (*p1 -*p2);
}

int main()
{
    sTwoStrings toBsorted[] = {
        { "David", "Manager" },
        { "Alice", "Sales" },
        { "Joanna", "Director" },
        { "Henry", "Admin" },
        { "Tim", "Sales" },
        { "Juan", "Admin" },
    };
#define ASIZE (sizeof(toBsorted)/sizeof(sTwoStrings))
    int k;

    qsort( (void*)toBsorted, ASIZE, sizeof(sTwoStrings),(int (*)(const void *, const void *))cmprStrgs); 

    for (k=0; k < ASIZE; k++)
        printf("%-6s : %s\n", toBsorted[k].key, toBsorted[k].value);

  return 0;
}
