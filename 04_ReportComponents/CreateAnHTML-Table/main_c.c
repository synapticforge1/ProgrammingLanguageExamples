// Rosetta Code: Create an HTML table - https://rosettacode.org/wiki/Create_an_HTML_table
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdio.h>

/* The random numbers (rand() % 10000) are replaced by one fixed table. */
static const int DATA[5][3] = {
   {4821, 7305, 1962}, {9140, 2577, 6038}, {3316, 8891, 5724},
   {7059, 1483, 9276}, {2648, 6512, 3897}
};

int main()
{
   int i;
   printf("<table>\n<tr><th></th><th>X</th><th>Y</th><th>Z</th></tr>\n");
   for (i = 0; i < 5; i++) {
      printf("<tr><td style=\"font-weight: bold;\">%d</td><td>%d</td><td>%d</td><td>%d</td></tr>\n", i + 1,
         DATA[i][0], DATA[i][1], DATA[i][2]);
   }
   printf("</table>\n");

   return 0;
}
