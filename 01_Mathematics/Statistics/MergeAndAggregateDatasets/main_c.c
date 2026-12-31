// Rosetta Code: Merge and aggregate datasets - https://rosettacode.org/wiki/Merge_and_aggregate_datasets
// Transliterated from main_py.py (Rosetta Code has no C solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define MAX_ROWS 16

typedef struct {
    int patient_id;
    char last_name[16];
} Patient;

typedef struct {
    int patient_id;
    char visit_date[11]; // ISO dates sort correctly as text; "" is no date
    int has_score;
    double score;
} Visit;

static const char *str_patients =
    "PATIENT_ID,LASTNAME\n"
    "1001,Hopper\n"
    "4004,Wirth\n"
    "3003,Kemeny\n"
    "2002,Gosling\n"
    "5005,Kurtz\n";

static const char *str_visits =
    "PATIENT_ID,VISIT_DATE,SCORE\n"
    "2002,2020-09-10,6.8\n"
    "1001,2020-09-17,5.5\n"
    "4004,2020-09-24,8.4\n"
    "2002,2020-10-08,\n"
    "1001,,6.6\n"
    "3003,2020-11-12,\n"
    "4004,2020-11-05,7.0\n"
    "1001,2020-11-19,5.3\n";

// copies the next field, which may be empty, and returns the text after its ',' or '\n'
static const char *next_field(const char *s, char *field, size_t size)
{
    size_t n = strcspn(s, ",\n");
    snprintf(field, size, "%.*s", (int)n, s);
    s += n;
    return *s ? s + 1 : s;
}

static const char *skip_header(const char *s)
{
    return strchr(s, '\n') + 1;
}

static int read_patients(const char *s, Patient *patients)
{
    char field[16];
    int n = 0;
    for (s = skip_header(s); *s && n < MAX_ROWS; n++) {
        s = next_field(s, field, sizeof field);
        patients[n].patient_id = atoi(field);
        s = next_field(s, patients[n].last_name, sizeof patients[n].last_name);
    }
    return n;
}

static int read_visits(const char *s, Visit *visits)
{
    char field[16];
    int n = 0;
    for (s = skip_header(s); *s && n < MAX_ROWS; n++) {
        s = next_field(s, field, sizeof field);
        visits[n].patient_id = atoi(field);
        s = next_field(s, visits[n].visit_date, sizeof visits[n].visit_date);
        s = next_field(s, field, sizeof field);
        visits[n].has_score = field[0] != '\0';
        visits[n].score = strtod(field, NULL);
    }
    return n;
}

int main(void)
{
    Patient patients[MAX_ROWS];
    Visit visits[MAX_ROWS];
    int patient_count = read_patients(str_patients, patients);
    int visit_count = read_visits(str_visits, visits);

    for (int i = 0; i < patient_count; i++) {
        const char *max_visit_date = "";
        double sum_score = 0.0;
        int scores = 0;
        for (int j = 0; j < visit_count; j++) {
            if (visits[j].patient_id != patients[i].patient_id) continue;
            if (strcmp(visits[j].visit_date, max_visit_date) > 0) max_visit_date = visits[j].visit_date;
            if (visits[j].has_score) {
                sum_score += visits[j].score;
                scores++;
            }
        }
        char mean_score[32] = "nan";
        if (scores > 0) snprintf(mean_score, sizeof mean_score, "%.1f", sum_score / scores);
        printf("Patient ID: %d, Last Name: %s, Max Visit Date: %s, Sum Score: %.1f, Mean Score: %s\n",
               patients[i].patient_id, patients[i].last_name,
               *max_visit_date ? max_visit_date : "None", sum_score, mean_score);
    }
    return 0;
}
