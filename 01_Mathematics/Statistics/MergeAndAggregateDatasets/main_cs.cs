// Rosetta Code: Merge and aggregate datasets - https://rosettacode.org/wiki/Merge_and_aggregate_datasets
// Based on the Rosetta Code C# solution (GFDL 1.3), adapted to the shared test data and output (patients in input order). See ATTRIBUTION.md.
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;

public static class MergeAndAggregateDatasets
{
    public static void Main()
    {
        string patientsCsv = @"
PATIENT_ID,LASTNAME
1001,Hopper
4004,Wirth
3003,Kemeny
2002,Gosling
5005,Kurtz";

        string visitsCsv = @"
PATIENT_ID,VISIT_DATE,SCORE
2002,2020-09-10,6.8
1001,2020-09-17,5.5
4004,2020-09-24,8.4
2002,2020-10-08,
1001,,6.6
3003,2020-11-12,
4004,2020-11-05,7.0
1001,2020-11-19,5.3";

        string format = "yyyy-MM-dd";
        // Note (.NET): numbers and dates follow the system's language (6.8 is 6,8 in German), so the invariant culture is named.
        var formatProvider = CultureInfo.InvariantCulture;
        char[] newLine = { '\r', '\n' };

        var patients = ParseCsv(
            patientsCsv.Split(newLine, StringSplitOptions.RemoveEmptyEntries),
            line => (PatientId: int.Parse(line[0], formatProvider), LastName: line[1]));

        var visits = ParseCsv(
            visitsCsv.Split(newLine, StringSplitOptions.RemoveEmptyEntries),
            line => (
                PatientId: int.Parse(line[0], formatProvider),
                VisitDate: DateTime.TryParse(line[1], formatProvider, DateTimeStyles.None, out var date) ? date : default(DateTime?),
                Score: double.TryParse(line[2], NumberStyles.Float, formatProvider, out double score) ? score : default(double?)
            )
        );

        var results =
            patients.GroupJoin(visits,
                p => p.PatientId,
                v => v.PatientId,
                (p, vs) => (
                    p.PatientId,
                    p.LastName,
                    LastVisit: vs.Max(v => v.VisitDate),
                    ScoreSum: vs.Sum(v => v.Score),
                    ScoreAvg: vs.Average(v => v.Score)
                )
            );

        foreach (var r in results) {
            string lastVisit = r.LastVisit?.ToString(format, formatProvider) ?? "None";
            string scoreSum = r.ScoreSum?.ToString("F1", formatProvider) ?? "nan";
            string scoreAvg = r.ScoreAvg?.ToString("F1", formatProvider) ?? "nan";
            Console.WriteLine($"Patient ID: {r.PatientId}, Last Name: {r.LastName}, Max Visit Date: {lastVisit}, Sum Score: {scoreSum}, Mean Score: {scoreAvg}");
        }
    }

    private static IEnumerable<T> ParseCsv<T>(string[] contents, Func<string[], T> constructor)
    {
        for (int i = 1; i < contents.Length; i++) {
            var line = contents[i].Split(',');
            yield return constructor(line);
        }
    }

}
