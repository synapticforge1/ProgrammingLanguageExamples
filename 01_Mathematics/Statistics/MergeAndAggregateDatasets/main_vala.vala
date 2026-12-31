// Rosetta Code: Merge and aggregate datasets - https://rosettacode.org/wiki/Merge_and_aggregate_datasets
// Transliterated from main_py.py (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Patient {
    public int patient_id;
    public string last_name;

    public Patient(int patient_id, string last_name) {
        this.patient_id = patient_id;
        this.last_name = last_name;
    }
}

class Visit {
    public int patient_id;
    public string? visit_date; // ISO dates sort correctly as text
    public double? score;

    public Visit(int patient_id, string? visit_date, double? score) {
        this.patient_id = patient_id;
        this.visit_date = visit_date;
        this.score = score;
    }
}

const string STR_PATIENTS = """PATIENT_ID,LASTNAME
1001,Hopper
4004,Wirth
3003,Kemeny
2002,Gosling
5005,Kurtz""";

const string STR_VISITS = """PATIENT_ID,VISIT_DATE,SCORE
2002,2020-09-10,6.8
1001,2020-09-17,5.5
4004,2020-09-24,8.4
2002,2020-10-08,
1001,,6.6
3003,2020-11-12,
4004,2020-11-05,7.0
1001,2020-11-19,5.3""";

void main() {
    var patients = new GenericArray<Patient>();
    // Note (Vala 0.56): split("\n")[1:] in the foreach itself reads freed memory, because a slice does not keep its array
    // alive; the array stays in a variable.
    string[] patient_lines = STR_PATIENTS.split("\n");
    foreach (unowned string line in patient_lines[1:]) {
        var parts = line.split(",");
        patients.add(new Patient(int.parse(parts[0]), parts[1]));
    }

    var visits_by_patient = new HashTable<int, GenericArray<Visit>>(direct_hash, direct_equal);
    string[] visit_lines = STR_VISITS.split("\n");
    foreach (unowned string line in visit_lines[1:]) {
        var parts = line.split(",");
        int patient_id = int.parse(parts[0]);
        string? visit_date = null;
        if (parts[1] != "") visit_date = parts[1];
        double? score = null;
        if (parts[2] != "") score = double.parse(parts[2]);
        if (!visits_by_patient.contains(patient_id)) {
            visits_by_patient[patient_id] = new GenericArray<Visit>();
        }
        visits_by_patient[patient_id].add(new Visit(patient_id, visit_date, score));
    }

    foreach (var patient in patients) {
        string? max_visit_date = null;
        double sum_score = 0.0;
        int scores = 0;
        if (visits_by_patient.contains(patient.patient_id)) {
            foreach (var visit in visits_by_patient[patient.patient_id]) {
                if (visit.visit_date != null && (max_visit_date == null || strcmp(visit.visit_date, max_visit_date) > 0)) {
                    max_visit_date = visit.visit_date;
                }
                if (visit.score != null) {
                    sum_score += visit.score;
                    scores++;
                }
            }
        }
        string mean_score = scores > 0 ? "%.1f".printf(sum_score / scores) : "nan";
        print("Patient ID: %d, Last Name: %s, Max Visit Date: %s, Sum Score: %.1f, Mean Score: %s\n",
            patient.patient_id, patient.last_name, max_visit_date ?? "None", sum_score, mean_score);
    }
}
