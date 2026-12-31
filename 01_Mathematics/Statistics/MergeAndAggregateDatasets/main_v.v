// Rosetta Code: Merge and aggregate datasets - https://rosettacode.org/wiki/Merge_and_aggregate_datasets
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data and output (patients in input order). See ATTRIBUTION.md.
// Left-join visits onto patients by PATIENT_ID, group by patient,
// and aggregate: maximum visit date (ISO dates compare correctly
// as text), sum and average of the non-empty scores. The two CSV inputs
// are the task's files, embedded so the program is self-contained.
import encoding.csv

const patients_csv = 'PATIENT_ID,LASTNAME
1001,Hopper
4004,Wirth
3003,Kemeny
2002,Gosling
5005,Kurtz
'

const visits_csv = 'PATIENT_ID,VISIT_DATE,SCORE
2002,2020-09-10,6.8
1001,2020-09-17,5.5
4004,2020-09-24,8.4
2002,2020-10-08,
1001,,6.6
3003,2020-11-12,
4004,2020-11-05,7.0
1001,2020-11-19,5.3
'

struct Agg {
mut:
	name       string
	last_visit string
	sum        f64
	count      int
}

fn parse_csv(text string) [][]string {
	mut reader := csv.new_reader(text)
	mut rows := [][]string{}
	for {
		row := reader.read() or { break }
		rows << row
	}
	return rows
}

fn fmt_num(x f64) string {
	return '${x:.1f}'
}

fn main() {
	patients := parse_csv(patients_csv)
	visits := parse_csv(visits_csv)
	mut by_id := map[string]&Agg{}
	mut order := []string{}
	for row in patients[1..] {
		id := row[0]
		by_id[id] = &Agg{
			name: row[1]
		}
		order << id
	}
	for row in visits[1..] {
		id := row[0]
		mut agg := by_id[id] or { continue }
		if row[1] != '' && row[1] > agg.last_visit {
			agg.last_visit = row[1]
		}
		if row[2] != '' {
			agg.sum += row[2].f64()
			agg.count++
		}
	}
	for id in order {
		agg := by_id[id] or { continue }
		date := if agg.last_visit != '' { agg.last_visit } else { 'None' }
		sum := fmt_num(agg.sum)
		avg := if agg.count > 0 { fmt_num(agg.sum / f64(agg.count)) } else { 'nan' }
		println('Patient ID: ${id}, Last Name: ${agg.name}, Max Visit Date: ${date}, Sum Score: ${sum}, Mean Score: ${avg}')
	}
}
