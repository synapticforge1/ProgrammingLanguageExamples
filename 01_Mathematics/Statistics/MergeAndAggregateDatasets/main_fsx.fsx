// Rosetta Code: Merge and aggregate datasets - https://rosettacode.org/wiki/Merge_and_aggregate_datasets
// Transliterated from main_py.py (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Globalization

type Patient = { PatientId: int; LastName: string }

type Visit = { VisitorId: int; VisitDate: DateOnly option; Score: float option }

type Result =
    { PatientId: int
      LastName: string
      MaxVisitDate: DateOnly option
      SumScore: float
      MeanScore: float }

    override this.ToString() =
        let date =
            match this.MaxVisitDate with
            | Some d -> d.ToString("yyyy-MM-dd", CultureInfo.InvariantCulture)
            | None -> "None"
        let mean = if Double.IsNaN this.MeanScore then "nan" else sprintf "%.1f" this.MeanScore
        sprintf "Patient ID: %d, Last Name: %s, Max Visit Date: %s, Sum Score: %.1f, Mean Score: %s"
            this.PatientId this.LastName date this.SumScore mean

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

let rows (text: string) =
    text.Trim().Split('\n') |> Array.skip 1 |> Array.map (fun line -> line.Trim().Split(','))

// an empty field is None
let field parse (s: string) = if s = "" then None else Some(parse s)

let patients: Patient[] =
    rows strPatients |> Array.map (fun parts -> { PatientId = int parts.[0]; LastName = parts.[1] })

let visits =
    rows strVisits
    |> Array.map (fun parts ->
        { VisitorId = int parts.[0]
          VisitDate = parts.[1] |> field (fun s -> DateOnly.Parse(s, CultureInfo.InvariantCulture))
          Score = parts.[2] |> field float })

let visitsByPatient = visits |> Array.groupBy (fun visit -> visit.VisitorId) |> Map.ofArray

let results =
    patients
    |> Array.map (fun patient ->
        let patientVisits = visitsByPatient |> Map.tryFind patient.PatientId |> Option.defaultValue [||]
        let dates = patientVisits |> Array.choose (fun visit -> visit.VisitDate)
        let scores = patientVisits |> Array.choose (fun visit -> visit.Score)
        { PatientId = patient.PatientId
          LastName = patient.LastName
          MaxVisitDate = if Array.isEmpty dates then None else Some(Array.max dates)
          SumScore = Array.sum scores
          MeanScore = if Array.isEmpty scores then nan else Array.average scores })

for result in results do
    printfn "%s" (result.ToString())
