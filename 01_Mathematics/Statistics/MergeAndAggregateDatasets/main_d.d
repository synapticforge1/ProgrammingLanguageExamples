// Rosetta Code: Merge and aggregate datasets - https://rosettacode.org/wiki/Merge_and_aggregate_datasets
// Transliterated from main_py.py (Rosetta Code has no D solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std.algorithm, std.array, std.conv, std.datetime.date, std.stdio, std.string, std.typecons;

struct Patient {
    int patientId;
    string lastName;
}

struct Visit {
    int patientId;
    Nullable!Date visitDate;
    Nullable!double score;
}

struct Result {
    int patientId;
    string lastName;
    Nullable!Date maxVisitDate;
    double sumScore;
    double meanScore; // double.nan prints as "nan"

    string toString() const {
        return format("Patient ID: %d, Last Name: %s, Max Visit Date: %s, Sum Score: %.1f, Mean Score: %.1f",
            patientId, lastName, maxVisitDate.isNull ? "None" : maxVisitDate.get.toISOExtString, sumScore, meanScore);
    }
}

immutable strPatients = "PATIENT_ID,LASTNAME
1001,Hopper
4004,Wirth
3003,Kemeny
2002,Gosling
5005,Kurtz";

immutable strVisits = "PATIENT_ID,VISIT_DATE,SCORE
2002,2020-09-10,6.8
1001,2020-09-17,5.5
4004,2020-09-24,8.4
2002,2020-10-08,
1001,,6.6
3003,2020-11-12,
4004,2020-11-05,7.0
1001,2020-11-19,5.3";

void main() {
    auto patients = strPatients.splitLines[1 .. $].map!(line => line.split(","))
        .map!(parts => Patient(parts[0].to!int, parts[1])).array;

    Visit[] visits;
    foreach (line; strVisits.splitLines[1 .. $]) {
        auto parts = line.split(",");
        auto visit = Visit(parts[0].to!int);
        if (!parts[1].empty) visit.visitDate = Date.fromISOExtString(parts[1]);
        if (!parts[2].empty) visit.score = parts[2].to!double;
        visits ~= visit;
    }

    Visit[][int] visitsByPatient;
    foreach (visit; visits) visitsByPatient[visit.patientId] ~= visit;

    Result[] results;
    foreach (patient; patients) {
        auto patientVisits = visitsByPatient.get(patient.patientId, []);
        auto dates = patientVisits.filter!(v => !v.visitDate.isNull).map!(v => v.visitDate.get).array;
        Nullable!Date maxVisitDate;
        if (!dates.empty) maxVisitDate = dates.maxElement;
        auto scores = patientVisits.filter!(v => !v.score.isNull).map!(v => v.score.get).array;
        const sumScore = scores.sum(0.0);
        const meanScore = scores.empty ? double.nan : sumScore / scores.length;
        results ~= Result(patient.patientId, patient.lastName, maxVisitDate, sumScore, meanScore);
    }

    results.each!writeln;
}
