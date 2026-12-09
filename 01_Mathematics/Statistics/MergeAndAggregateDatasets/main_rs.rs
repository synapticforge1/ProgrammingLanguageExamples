---
[dependencies]
chrono = "0.4"
---

use chrono::{NaiveDate};
use std::collections::HashMap;

#[derive(Debug, Clone)]
struct Patient {
    patient_id: i32,
    last_name: String,
}

#[derive(Debug)]
struct Visit {
    patient_id: i32,
    visit_date: Option<NaiveDate>,
    score: Option<f64>,
}

#[derive(Debug)]
struct Result {
    patient_id: i32,
    last_name: String,
    max_visit_date: Option<NaiveDate>,
    sum_score: f64,
    mean_score: f64,
}

impl std::fmt::Display for Result {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        let date_str = self.max_visit_date
            .map(|d| d.format("%Y-%m-%d").to_string())
            .unwrap_or_else(|| "N/A".to_string());
        
        write!(
            f,
            "Patient ID: {}, Last Name: {}, Max Visit Date: {}, Sum Score: {:.1}, Mean Score: {:.1}",
            self.patient_id, self.last_name, date_str, self.sum_score, self.mean_score
        )
    }
}

fn main() {
    let str_patients = "
PATIENT_ID,LASTNAME
1001,Hopper
4004,Wirth
3003,Kemeny
2002,Gosling
5005,Kurtz
";

    let patients: Vec<Patient> = str_patients.trim().lines()
        .skip(1)
        .filter_map(|line| {
            let parts: Vec<&str> = line.split(',').collect();
            if parts.len() == 2 {
                Some(Patient {
                    patient_id: parts[0].parse().ok()?,
                    last_name: parts[1].to_string(),
                })
            } else {
                None
            }
        })
        .collect();

    let str_visits = "
PATIENT_ID,VISIT_DATE,SCORE
2002,2020-09-10,6.8
1001,2020-09-17,5.5
4004,2020-09-24,8.4
2002,2020-10-08,
1001,,6.6
3003,2020-11-12,
4004,2020-11-05,7.0
1001,2020-11-19,5.3
";

    let visits: Vec<Visit> = str_visits.trim().lines()
        .skip(1)
        .filter_map(|line| {
            let parts: Vec<&str> = line.split(',').collect();
            let patient_id = parts[0].parse().ok()?;
            
            let visit_date = if parts.len() > 1 && !parts[1].is_empty() {
                NaiveDate::parse_from_str(parts[1], "%Y-%m-%d").ok()
            } else {
                None
            };

            let score = if parts.len() > 2 && !parts[2].is_empty() {
                parts[2].parse::<f64>().ok()
            } else {
                None
            };

            Some(Visit { patient_id, visit_date, score })
        })
        .collect();

    // Group visits by Patient ID
    let mut visits_by_patient: HashMap<i32, Vec<&Visit>> = HashMap::new();
    for visit in &visits {
        visits_by_patient.entry(visit.patient_id).or_default().push(visit);
    }

    // Process results
    let results: Vec<Result> = patients.iter().map(|patient| {
        let patient_visits = visits_by_patient.get(&patient.patient_id);
        
        let max_visit_date = patient_visits.and_then(|v_list| {
            v_list.iter()
                .filter_map(|v| v.visit_date)
                .max()
        });

        let scores: Vec<f64> = patient_visits.map(|v_list| {
            v_list.iter().filter_map(|v| v.score).collect()
        }).unwrap_or_default();

        let sum_score: f64 = scores.iter().sum();
        let mean_score = if !scores.is_empty() {
            sum_score / scores.len() as f64
        } else {
            f64::NAN
        };

        Result {
            patient_id: patient.patient_id,
            last_name: patient.last_name.clone(),
            max_visit_date,
            sum_score,
            mean_score,
        }
    }).collect();

    for result in results {
        println!("{}", result);
    }
}