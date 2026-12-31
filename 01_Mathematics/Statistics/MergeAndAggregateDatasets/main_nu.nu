# Rosetta Code: Merge and aggregate datasets - https://rosettacode.org/wiki/Merge_and_aggregate_datasets
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let str_patients = "PATIENT_ID,LASTNAME
1001,Hopper
4004,Wirth
3003,Kemeny
2002,Gosling
5005,Kurtz"

let str_visits = "PATIENT_ID,VISIT_DATE,SCORE
2002,2020-09-10,6.8
1001,2020-09-17,5.5
4004,2020-09-24,8.4
2002,2020-10-08,
1001,,6.6
3003,2020-11-12,
4004,2020-11-05,7.0
1001,2020-11-19,5.3"

let patients = ($str_patients | from csv --no-infer)
let visits = ($str_visits | from csv --no-infer)

for patient in $patients {
    let patient_visits = ($visits | where PATIENT_ID == $patient.PATIENT_ID)
    # ISO dates sort correctly as text; an empty field is an empty string
    let dates = ($patient_visits | get VISIT_DATE | where $it != "" | sort)
    let max_visit_date = (if ($dates | is-empty) { "None" } else { $dates | last })
    let scores = ($patient_visits | get SCORE | where $it != "" | into float)
    let sum_score = ($scores | reduce --fold 0.0 {|score, sum| $sum + $score })
    let mean_score = (if ($scores | is-empty) { "nan" } else { $sum_score / ($scores | length) | into string --decimals 1 })
    print ([
        $"Patient ID: ($patient.PATIENT_ID), Last Name: ($patient.LASTNAME), Max Visit Date: ($max_visit_date), "
        $"Sum Score: ($sum_score | into string --decimals 1), Mean Score: ($mean_score)"
    ] | str join)
}
