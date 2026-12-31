// Rosetta Code: Merge and aggregate datasets - https://rosettacode.org/wiki/Merge_and_aggregate_datasets
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

struct Patient
{
    int patient_id;
    String last_name;
}

struct Visit
{
    int patient_id;
    String visit_date; // ISO dates sort correctly as text; "" is no date
    bool has_score;
    double score;
}

const String STR_PATIENTS = `PATIENT_ID,LASTNAME
1001,Hopper
4004,Wirth
3003,Kemeny
2002,Gosling
5005,Kurtz`;

const String STR_VISITS = `PATIENT_ID,VISIT_DATE,SCORE
2002,2020-09-10,6.8
1001,2020-09-17,5.5
4004,2020-09-24,8.4
2002,2020-10-08,
1001,,6.6
3003,2020-11-12,
4004,2020-11-05,7.0
1001,2020-11-19,5.3`;

fn int compare_text(String a, String b)
{
    for (int i = 0; i < a.len && i < b.len; i++)
    {
        if (a[i] != b[i]) return (int)a[i] - (int)b[i];
    }
    return (int)a.len - (int)b.len;
}

fn void main()
{
    String[] patient_lines = STR_PATIENTS.tsplit("\n")[1..];
    Patient[] patients = mem::talloc_array(Patient, patient_lines.len);
    foreach (i, line : patient_lines)
    {
        String[] parts = line.tsplit(",");
        patients[i] = { parts[0].to_int()!!, parts[1] };
    }

    String[] visit_lines = STR_VISITS.tsplit("\n")[1..];
    Visit[] visits = mem::talloc_array(Visit, visit_lines.len);
    foreach (i, line : visit_lines)
    {
        String[] parts = line.tsplit(",");
        bool has_score = parts[2].len > 0;
        visits[i] = { parts[0].to_int()!!, parts[1], has_score, has_score ? parts[2].to_double()!! : 0.0 };
    }

    foreach (patient : patients)
    {
        String max_visit_date = "";
        double sum_score = 0.0;
        int scores = 0;
        foreach (visit : visits)
        {
            if (visit.patient_id != patient.patient_id) continue;
            if (compare_text(visit.visit_date, max_visit_date) > 0) max_visit_date = visit.visit_date;
            if (visit.has_score)
            {
                sum_score += visit.score;
                scores++;
            }
        }
        String mean_score = scores > 0 ? string::tformat("%.1f", sum_score / scores) : "nan";
        io::printfn("Patient ID: %d, Last Name: %s, Max Visit Date: %s, Sum Score: %.1f, Mean Score: %s",
            patient.patient_id, patient.last_name, max_visit_date.len > 0 ? max_visit_date : "None", sum_score, mean_score);
    }
}
