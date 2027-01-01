// Rosetta Code: Text processing/1 - https://rosettacode.org/wiki/Text_processing/1
// Based on the Rosetta Code C solution (GFDL 1.3) saved earlier in this collection (TextProcessing_1_c.c), adapted to the shared test data. See ATTRIBUTION.md.
// Changed (D99): a first field of more than 39 characters is cut (it overflowed the date).
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static int badHrs, maxBadHrs;

static double hrsTot = 0.0;
static int rdgsTot = 0;
char bhEndDate[40];

/* Splits one line into whitespace separated fields, prints its statistics and
   updates the file totals. Returns 0 for a badly formatted line. */
int mungeLine( char *line, int lno )
{
    char date[40], *tkn;
    char *fields[64];
    int nf = 0;
    int   flag;
    double hrsSum = 0.0;
    int   hrsCnt = 0;
    double avg;

    for (tkn = strtok(line, " \t\r\n"); tkn && nf < 64; tkn = strtok(NULL, " \t\r\n"))
        fields[nf++] = tkn;
    if (nf == 0) return 1;
    snprintf(date, sizeof date, "%s", fields[0]);
    if (nf != 49) {
        printf("Line:  %s does not have 49 fields and has been ignored\n", date);
        return 1;
    }
    for (int i = 1; i < nf; i += 2) {
        flag = atoi(fields[i + 1]);
        if (flag > 0) {
            hrsSum += strtod(fields[i], NULL);
            hrsCnt += 1;
            if (maxBadHrs < badHrs) {
                maxBadHrs = badHrs;
                strcpy(bhEndDate, date);
            }
            badHrs = 0;
        }
        else {
            badHrs += 1;
        }
    }
    avg = (hrsCnt > 0)? hrsSum/hrsCnt : 0.0;
    printf("Line:  %s  Reject: %2d  Accept: %2d  Line_tot: %7.3f  Line_avg: %7.3f\n",
           date, 24-hrsCnt, hrsCnt, hrsSum, avg);
    hrsTot += hrsSum;
    rdgsTot += hrsCnt;
    return 1;
}

int main()
{
    FILE *infile;
    int lineNo = 0;
    char line[4096];
    char lastDate[40] = "";
    const char *ifilename = "rsc/readings.txt";

    infile = fopen(ifilename, "rb");
    if (!infile) {
        printf("Can't open %s\n", ifilename);
        exit(1);
    }
    while (NULL != fgets(line, sizeof line, infile)) {
        lineNo += 1;
        sscanf(line, "%39s", lastDate);
        if (0 == mungeLine(line, lineNo))
            printf("Bad line at %d",lineNo);
    }
    fclose(infile);

    if (badHrs > maxBadHrs) {
        maxBadHrs = badHrs;
        strcpy(bhEndDate, lastDate);
    }
    printf("\nFile     = readings.txt\n");
    printf("Total    = %7.3f\n", hrsTot);
    printf("Readings = %d\n", rdgsTot);
    printf("Average  = %-7.3f\n", rdgsTot > 0 ? hrsTot/rdgsTot : 0.0);
    printf("\nMaximum run of %d consecutive false readings\n", maxBadHrs);
    printf("ends at line starting with date: %s\n", bhEndDate);
    return 0;
}
