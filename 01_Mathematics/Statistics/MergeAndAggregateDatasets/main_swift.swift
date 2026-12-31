// Rosetta Code: Merge and aggregate datasets - https://rosettacode.org/wiki/Merge_and_aggregate_datasets
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

struct Patient {
    let patientId: Int
    let lastName: String
}

struct Visit {
    let patientId: Int
    let visitDate: String?  // ISO dates sort correctly as text
    let score: Double?
}

struct Result: CustomStringConvertible {
    let patientId: Int
    let lastName: String
    let maxVisitDate: String?
    let sumScore: Double
    let meanScore: Double

    var description: String {
        let sum = String(format: "%.1f", sumScore)
        let mean = meanScore.isNaN ? "nan" : String(format: "%.1f", meanScore)
        return "Patient ID: \(patientId), Last Name: \(lastName), Max Visit Date: \(maxVisitDate ?? "None"), "
            + "Sum Score: \(sum), Mean Score: \(mean)"
    }
}

let strPatients = """
PATIENT_ID,LASTNAME
1001,Hopper
4004,Wirth
3003,Kemeny
2002,Gosling
5005,Kurtz
"""

let strVisits = """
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

func rows(_ text: String) -> [[String]] {
    text.split(separator: "\n").dropFirst().map { line in
        line.split(separator: ",", omittingEmptySubsequences: false).map(String.init)
    }
}

let patients = rows(strPatients).map { Patient(patientId: Int($0[0])!, lastName: $0[1]) }
let visits = rows(strVisits).map { parts in
    Visit(patientId: Int(parts[0])!, visitDate: parts[1].isEmpty ? nil : parts[1], score: Double(parts[2]))
}

let visitsByPatient = Dictionary(grouping: visits, by: { $0.patientId })

let results = patients.map { patient -> Result in
    let patientVisits = visitsByPatient[patient.patientId] ?? []
    let maxVisitDate = patientVisits.compactMap { $0.visitDate }.max()
    let scores = patientVisits.compactMap { $0.score }
    let sumScore = scores.reduce(0.0, +)
    let meanScore = scores.isEmpty ? Double.nan : sumScore / Double(scores.count)
    return Result(patientId: patient.patientId, lastName: patient.lastName, maxVisitDate: maxVisitDate,
                  sumScore: sumScore, meanScore: meanScore)
}

for result in results {
    print(result)
}
