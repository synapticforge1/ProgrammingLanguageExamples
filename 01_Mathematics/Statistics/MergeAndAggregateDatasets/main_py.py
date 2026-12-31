# Rosetta Code: Merge and aggregate datasets - https://rosettacode.org/wiki/Merge_and_aggregate_datasets
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
from datetime import date
from dataclasses import dataclass
from typing import List, Optional
import statistics

@dataclass
class Patient:
    patient_id: int
    last_name: str

@dataclass
class Visit:
    patient_id: int
    visit_date: Optional[date]
    score: Optional[float]

@dataclass
class Result:
    patient_id: int
    last_name: str
    max_visit_date: Optional[date]
    sum_score: float
    mean_score: float

    def __str__(self):
        return f"Patient ID: {self.patient_id}, Last Name: {self.last_name}, Max Visit Date: {self.max_visit_date}, Sum Score: {self.sum_score:.1f}, Mean Score: {self.mean_score:.1f}"

def main():
    str_patients = """
    PATIENT_ID,LASTNAME
    1001,Hopper
    4004,Wirth
    3003,Kemeny
    2002,Gosling
    5005,Kurtz
    """
    patients = [Patient(int(parts[0]), parts[1]) for parts in 
                (line.strip().split(',') for line in str_patients.strip().split('\n')[1:])]

    str_visits = """
    PATIENT_ID,VISIT_DATE,SCORE
    2002,2020-09-10,6.8
    1001,2020-09-17,5.5
    4004,2020-09-24,8.4
    2002,2020-10-08,
    1001,,6.6
    3003,2020-11-12,
    4004,2020-11-05,7.0
    1001,2020-11-19,5.3
    """
    visits = []
    for line in str_visits.strip().split('\n')[1:]:
        parts = line.strip().split(',')
        visit_date = date.fromisoformat(parts[1]) if parts[1] else None
        score = float(parts[2]) if len(parts) > 2 and parts[2] else None
        visits.append(Visit(int(parts[0]), visit_date, score))

    visits_by_patient = {}
    for visit in visits:
        visits_by_patient.setdefault(visit.patient_id, []).append(visit)

    results = []
    for patient in patients:
        patient_visits = visits_by_patient.get(patient.patient_id, [])
        max_visit_date = max((visit.visit_date for visit in patient_visits if visit.visit_date), default=None)
        scores = [visit.score for visit in patient_visits if visit.score is not None]
        sum_score = sum(scores)
        mean_score = statistics.mean(scores) if scores else float('nan')
        results.append(Result(patient.patient_id, patient.last_name, max_visit_date, sum_score, mean_score))

    for result in results:
        print(result)

if __name__ == "__main__":
    main()

