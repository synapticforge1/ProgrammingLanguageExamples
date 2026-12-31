// Rosetta Code: Merge and aggregate datasets - https://rosettacode.org/wiki/Merge_and_aggregate_datasets
// Transliterated from main_py.py (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
class Patient {
  final int patientId;
  final String lastName;
  Patient(this.patientId, this.lastName);
}

class Visit {
  final int patientId;
  final String? visitDate; // ISO dates sort correctly as text
  final double? score;
  Visit(this.patientId, this.visitDate, this.score);
}

class Result {
  final int patientId;
  final String lastName;
  final String? maxVisitDate;
  final double sumScore;
  final double meanScore;
  Result(this.patientId, this.lastName, this.maxVisitDate, this.sumScore, this.meanScore);

  @override
  String toString() {
    final mean = meanScore.isNaN ? 'nan' : meanScore.toStringAsFixed(1);
    return 'Patient ID: $patientId, Last Name: $lastName, Max Visit Date: ${maxVisitDate ?? 'None'}, '
        'Sum Score: ${sumScore.toStringAsFixed(1)}, Mean Score: $mean';
  }
}

const strPatients = '''
PATIENT_ID,LASTNAME
1001,Hopper
4004,Wirth
3003,Kemeny
2002,Gosling
5005,Kurtz
''';

const strVisits = '''
PATIENT_ID,VISIT_DATE,SCORE
2002,2020-09-10,6.8
1001,2020-09-17,5.5
4004,2020-09-24,8.4
2002,2020-10-08,
1001,,6.6
3003,2020-11-12,
4004,2020-11-05,7.0
1001,2020-11-19,5.3
''';

Iterable<List<String>> rows(String text) =>
    text.trim().split('\n').skip(1).map((line) => line.trim().split(','));

void main() {
  final patients = [for (final parts in rows(strPatients)) Patient(int.parse(parts[0]), parts[1])];
  final visits = [
    for (final parts in rows(strVisits))
      Visit(int.parse(parts[0]), parts[1].isEmpty ? null : parts[1], double.tryParse(parts[2]))
  ];

  final visitsByPatient = <int, List<Visit>>{};
  for (final visit in visits) {
    visitsByPatient.putIfAbsent(visit.patientId, () => []).add(visit);
  }

  final results = <Result>[];
  for (final patient in patients) {
    final patientVisits = visitsByPatient[patient.patientId] ?? <Visit>[];
    String? maxVisitDate;
    for (final date in patientVisits.map((visit) => visit.visitDate).nonNulls) {
      if (maxVisitDate == null || date.compareTo(maxVisitDate) > 0) maxVisitDate = date;
    }
    final scores = patientVisits.map((visit) => visit.score).nonNulls.toList();
    final sumScore = scores.fold(0.0, (sum, score) => sum + score);
    final meanScore = scores.isEmpty ? double.nan : sumScore / scores.length;
    results.add(Result(patient.patientId, patient.lastName, maxVisitDate, sumScore, meanScore));
  }

  results.forEach(print);
}
