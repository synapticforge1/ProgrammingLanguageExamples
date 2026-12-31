// Rosetta Code: Merge and aggregate datasets - https://rosettacode.org/wiki/Merge_and_aggregate_datasets
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strconv"
import "core:strings"

Patient :: struct {
	patient_id: int,
	last_name:  string,
}

Visit :: struct {
	patient_id: int,
	visit_date: Maybe(string), // ISO dates sort correctly as text
	score:      Maybe(f64),
}

STR_PATIENTS :: `PATIENT_ID,LASTNAME
1001,Hopper
4004,Wirth
3003,Kemeny
2002,Gosling
5005,Kurtz`

STR_VISITS :: `PATIENT_ID,VISIT_DATE,SCORE
2002,2020-09-10,6.8
1001,2020-09-17,5.5
4004,2020-09-24,8.4
2002,2020-10-08,
1001,,6.6
3003,2020-11-12,
4004,2020-11-05,7.0
1001,2020-11-19,5.3`

main :: proc() {
	patients: [dynamic]Patient
	for line in strings.split_lines(STR_PATIENTS)[1:] {
		parts := strings.split(line, ",")
		id, _ := strconv.parse_int(parts[0])
		append(&patients, Patient{id, parts[1]})
	}

	visits_by_patient: map[int][dynamic]Visit
	for line in strings.split_lines(STR_VISITS)[1:] {
		parts := strings.split(line, ",")
		id, _ := strconv.parse_int(parts[0])
		visit := Visit{patient_id = id}
		if parts[1] != "" {
			visit.visit_date = parts[1]
		}
		if score, ok := strconv.parse_f64(parts[2]); ok {
			visit.score = score
		}
		if id not_in visits_by_patient {
			visits_by_patient[id] = {}
		}
		append(&visits_by_patient[id], visit)
	}

	for patient in patients {
		max_visit_date := ""
		sum_score := 0.0
		scores := 0
		for visit in visits_by_patient[patient.patient_id] {
			if date, ok := visit.visit_date.?; ok && date > max_visit_date {
				max_visit_date = date
			}
			if score, ok := visit.score.?; ok {
				sum_score += score
				scores += 1
			}
		}
		date := max_visit_date if max_visit_date != "" else "None"
		mean_score := fmt.tprintf("%.1f", sum_score / f64(scores)) if scores > 0 else "nan"
		fmt.printfln(
			"Patient ID: %d, Last Name: %s, Max Visit Date: %s, Sum Score: %.1f, Mean Score: %s",
			patient.patient_id, patient.last_name, date, sum_score, mean_score,
		)
	}
}
