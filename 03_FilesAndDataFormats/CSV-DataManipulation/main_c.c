// Rosetta Code: CSV data manipulation - https://rosettacode.org/wiki/CSV_data_manipulation
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to add the SUM column, work in work_c/ on a copy of rsc/data.csv and print the result (D82); removal retries (Windows can briefly hold a deleted file). See ATTRIBUTION.md.
// Changed (D99): a row with missing cells, an empty file and a last row without cells are handled; they read or wrote outside the table.
#define _GNU_SOURCE
#define bool int
#include <stdio.h>
#include <stdlib.h> /* malloc...*/
#include <string.h> /* strtok...*/
#include <ctype.h>
#include <errno.h>
#ifdef _WIN32
#include <direct.h>
#include <io.h>
#include <windows.h>
#define MKDIR(p) _mkdir(p)
#define RMDIR(p) _rmdir(p)
#define EXISTS(p) (_access(p, 0) == 0)
#define SLEEP_MS(n) Sleep(n)
#else
#include <sys/stat.h>
#include <unistd.h>
#define MKDIR(p) mkdir(p, 0777)
#define RMDIR(p) rmdir(p)
#define EXISTS(p) (access(p, F_OK) == 0)
#define SLEEP_MS(n) usleep((n) * 1000)
#endif


/**
 * How to read a CSV file ?
 */


typedef struct {
   char * delim;
   unsigned int rows;
   unsigned int cols;
   char ** table;
} CSV;


/** 
 * Utility function to trim whitespaces from left & right of a string
 */
int trim(char ** str) {
   int trimmed = 0;
   int n;
   int len;
   
   len = strlen(*str);
   n = len - 1;
   /* from right */
   while((n>=0) && isspace((*str)[n])) {
      (*str)[n] = '\0'; 
      trimmed += 1;
      n--;
   }

   /* from left */
   n = 0;
   while((n < len) && (isspace((*str)[0]))) {
      (*str)[0] = '\0'; 
      *str = (*str)+1;
      trimmed += 1;
      n++;
   }
   return trimmed;
}


/** 
 * De-allocate csv structure 
 */
int csv_destroy(CSV * csv) {
   if (csv == NULL) { return 0; }
   if (csv->table != NULL) { free(csv->table); }
   if (csv->delim != NULL) { free(csv->delim); }
   free(csv);
   return 0;
}


/**
 * Allocate memory for a CSV structure 
 */
CSV * csv_create(unsigned int cols, unsigned int rows) {
   CSV * csv;
   
   csv = malloc(sizeof(CSV));
   csv->rows = rows;
   csv->cols = cols;
   csv->delim = strdup(",");

   csv->table = calloc((size_t)cols * rows + 1, sizeof(char *));
   if (csv->table == NULL) { goto error; }

   return csv;

error:
   csv_destroy(csv);
   return NULL;
}


/**
 * Get value in CSV table at COL, ROW
 */
char * csv_get(CSV * csv, unsigned int col, unsigned int row) {
   size_t idx;
   idx = col + ((size_t)row * csv->cols);
   return csv->table[idx];
}


/**
 * Set value in CSV table at COL, ROW
 */
int csv_set(CSV * csv, unsigned int col, unsigned int row, char * value) {
   size_t idx;
   idx = col + ((size_t)row * csv->cols);
   csv->table[idx] = value;
   return 0;
}

/**
 * Resize CSV table
 */
int csv_resize(CSV * old_csv, unsigned int new_cols, unsigned int new_rows) {
   unsigned int cur_col, 
             cur_row, 
             max_cols,
             max_rows;
   CSV * new_csv;
   char * content;
   bool in_old, in_new;

   /* Build a new (fake) csv */
   new_csv = csv_create(new_cols, new_rows);
   if (new_csv == NULL) { goto error; }

   new_csv->rows = new_rows;
   new_csv->cols = new_cols;


   max_cols = (new_cols > old_csv->cols)? new_cols : old_csv->cols;
   max_rows = (new_rows > old_csv->rows)? new_rows : old_csv->rows;

   for (cur_col=0; cur_col<max_cols; cur_col++) {
      for (cur_row=0; cur_row<max_rows; cur_row++) {
         in_old = (cur_col < old_csv->cols) && (cur_row < old_csv->rows);
         in_new = (cur_col < new_csv->cols) && (cur_row < new_csv->rows);

         if (in_old && in_new) {
            /* re-link data */
            content = csv_get(old_csv, cur_col, cur_row);
            csv_set(new_csv, cur_col, cur_row, content);
         } else if (in_old) {
            /* destroy data */
            content = csv_get(old_csv, cur_col, cur_row);
            free(content);
         } else { /* skip */ }
      }
   }
   /* on rows */     
   free(old_csv->table);
   old_csv->rows = new_rows;
   old_csv->cols = new_cols;
   old_csv->table = new_csv->table;
   new_csv->table = NULL;
   csv_destroy(new_csv);

   return 0;

error:
   printf("Unable to resize CSV table: error %d - %s\n", errno, strerror(errno));
   return -1;
}


/**
 * Open CSV file and load its content into provided CSV structure
 **/
int csv_open(CSV * csv, char * filename) {
   FILE * fp;
   unsigned int m_rows;
   unsigned int m_cols, cols;
   char line[2048];
   char * lineptr;
   char * token;


   fp = fopen(filename, "r");
   if (fp == NULL) { goto error; }

   m_rows = 0;
   m_cols = 0;
   while(fgets(line, sizeof(line), fp) != NULL) {
      m_rows += 1;
      cols = 0;
      lineptr = line;
      while ((token = strtok(lineptr, csv->delim)) != NULL) {
         lineptr = NULL;
         trim(&token);
            cols += 1;
         if (cols > m_cols) { m_cols = cols; }
            if (csv_resize(csv, m_cols, m_rows) != 0) { fclose(fp); return -1; }
            csv_set(csv, cols-1, m_rows-1, strdup(token));
        }
   }

   fclose(fp);
   return csv_resize(csv, m_cols, m_rows); /* rows after the last cell */

error:
   printf("Unable to open %s for reading.", filename);
   return -1;
}


/**
 * Open CSV file and save CSV structure content into it
 **/
int csv_save(CSV * csv, char * filename) {
   FILE * fp;
   int row, col;
   char * content;

   fp = fopen(filename, "w");
   for (row=0; row<csv->rows; row++) {
      for (col=0; col<csv->cols; col++) {
         content = csv_get(csv, col, row);
            fprintf(fp, "%s%s", content ? content : "", 
                  ((col == csv->cols-1) ? "" : csv->delim) );
      }
        fprintf(fp, "\n");
   }

   fclose(fp);
   return 0;
}


// Windows can briefly hold a deleted file, so removal retries.
static void remove_work(void) {
   for (int i = 0; i < 50; i++) {
      remove("work_c/data.csv");
      remove("work_c/data_revised.csv");
      RMDIR("work_c");
      if (!EXISTS("work_c")) return;
      SLEEP_MS(20);
   }
   RMDIR("work_c");
   if (EXISTS("work_c")) { printf("cannot remove work_c\n"); exit(1); }
}

/** 
 * Copy rsc/data.csv into the work folder, add the SUM column, save and print it
 */
int main(int argc, char ** argv) {
   CSV * csv;
   FILE * in;
   FILE * out;
   char line[2048];
   unsigned int row, col, cols, rows;
   int sum;
   char * cell;
   char buf[32];
   size_t n;

   remove_work();
   if (MKDIR("work_c") == -1 && errno != EEXIST) { perror("work_c"); return 1; }
   in = fopen("rsc/data.csv", "rb");
   out = fopen("work_c/data.csv", "wb");
   if (in == NULL || out == NULL) { printf("Unable to copy rsc/data.csv\n"); return 1; }
   while ((n = fread(line, 1, sizeof(line), in)) > 0) { fwrite(line, 1, n, out); }
   fclose(in);
   fclose(out);

   csv = csv_create(0, 0);
   if (csv == NULL || csv_open(csv, "work_c/data.csv") != 0 || csv->rows == 0) {
      printf("rsc/data.csv has no data\n");
      remove_work();
      return 1;
   }

   cols = csv->cols;
   rows = csv->rows;
   if (csv_resize(csv, cols + 1, rows) != 0) { remove_work(); return 1; }
   csv_set(csv, cols, 0, strdup("SUM"));
   for (row = 1; row < rows; row++) {
      sum = 0;
      for (col = 0; col < cols; col++) {
         cell = csv_get(csv, col, row);
         if (cell != NULL) { sum += atoi(cell); }
      }
      snprintf(buf, sizeof(buf), "%d", sum);
      csv_set(csv, cols, row, strdup(buf));
   }
   csv_save(csv, "work_c/data_revised.csv");
   csv_destroy(csv);

   in = fopen("work_c/data_revised.csv", "r");
   while (fgets(line, sizeof(line), in) != NULL) { fputs(line, stdout); }
   fclose(in);

   remove_work();
   return 0;
}
