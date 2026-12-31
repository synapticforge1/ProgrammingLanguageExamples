# Rosetta Code: Merge and aggregate datasets - https://rosettacode.org/wiki/Merge_and_aggregate_datasets
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script

comptime str_patients = """PATIENT_ID,LASTNAME
1001,Hopper
4004,Wirth
3003,Kemeny
2002,Gosling
5005,Kurtz"""

comptime str_visits = """PATIENT_ID,VISIT_DATE,SCORE
2002,2020-09-10,6.8
1001,2020-09-17,5.5
4004,2020-09-24,8.4
2002,2020-10-08,
1001,,6.6
3003,2020-11-12,
4004,2020-11-05,7.0
1001,2020-11-19,5.3"""


struct Patient(Copyable, Movable):
    var patient_id: Int
    var last_name: String

    def __init__(out self, patient_id: Int, last_name: String):
        self.patient_id = patient_id
        self.last_name = last_name


struct Visit(Copyable, Movable):
    var patient_id: Int
    var visit_date: String  # ISO dates sort correctly as text; "" is no date
    var score: Optional[Float64]

    def __init__(out self, patient_id: Int, visit_date: String, score: Optional[Float64]):
        self.patient_id = patient_id
        self.visit_date = visit_date
        self.score = score


def rows(text: String) -> List[List[String]]:
    var out = List[List[String]]()
    var first = True
    for line in text.split("\n"):
        if first:
            first = False
            continue
        var parts = List[String]()
        for part in String(line).split(","):
            parts.append(String(part))
        out.append(parts^)
    return out^


def main() raises:
    var patients = List[Patient]()
    for parts in rows(str_patients):
        patients.append(Patient(atol(parts[0]), parts[1]))

    var visits_by_patient = Dict[Int, List[Visit]]()
    for parts in rows(str_visits):
        var patient_id = atol(parts[0])
        var score = Optional[Float64](None)
        if parts[2] != "":
            score = atof(parts[2])
        if patient_id not in visits_by_patient:
            visits_by_patient[patient_id] = List[Visit]()
        visits_by_patient[patient_id].append(Visit(patient_id, parts[1], score))

    for patient in patients:
        var max_visit_date = String("")
        var sum_score = 0.0
        var scores = 0
        if patient.patient_id in visits_by_patient:
            for visit in visits_by_patient[patient.patient_id]:
                if visit.visit_date > max_visit_date:
                    max_visit_date = visit.visit_date
                if visit.score:
                    sum_score += visit.score.value()
                    scores += 1
        if max_visit_date == "":
            max_visit_date = "None"
        # Note (Mojo 1.2): format() takes no precision such as {:.1f}; a value rounded to one decimal prints its shortest form.
        var mean_score = String("nan")
        if scores > 0:
            mean_score = String(round(sum_score / Float64(scores), 1))
        print(
            "Patient ID: {}, Last Name: {}, Max Visit Date: {}, Sum Score: {}, Mean Score: {}".format(
                patient.patient_id, patient.last_name, max_visit_date, round(sum_score, 1), mean_score
            )
        )
