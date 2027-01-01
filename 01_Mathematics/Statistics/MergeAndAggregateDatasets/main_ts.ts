// Rosetta Code: Merge and aggregate datasets - https://rosettacode.org/wiki/Merge_and_aggregate_datasets
// Existing TypeScript version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D5): a missing date prints as None and a missing mean as nan, as in main_py.py; dates no longer shift by a day east of UTC.
// @ts-ignore
import { format, parse } from 'npm:date-fns@4.4.0';

class Patient {
    constructor(
        public patientId: number,
        public lastName: string
    ) {}
}

class Visit {
    constructor(
        public patientId: number,
        public visitDate: Date | null,
        public score: number | null
    ) {}
}

class Result {
    constructor(
        public patientId: number,
        public lastName: string,
        public maxVisitDate: Date | null,
        public sumScore: number,
        public meanScore: number
    ) {}

    toString(): string {
        // Note (time zone east of UTC): parse() gives midnight local time, and toISOString() would print the day before in UTC,
        // so the date is formatted in local time.
        const maxVisitDate = this.maxVisitDate ? format(this.maxVisitDate, 'yyyy-MM-dd') : 'None';
        const meanScore = Number.isNaN(this.meanScore) ? 'nan' : this.meanScore.toFixed(1);
        return `Patient ID: ${this.patientId}, Last Name: ${this.lastName}, Max Visit Date: ${maxVisitDate}, Sum Score: ${this.sumScore.toFixed(1)}, Mean Score: ${meanScore}`;
    }
}

(function main() {
    const strPatients = `
PATIENT_ID,LASTNAME
1001,Hopper
4004,Wirth
3003,Kemeny
2002,Gosling
5005,Kurtz
`;

    const patients: Patient[] = strPatients.trim().split('\n')
        .slice(1)
        .map(line => {
            const [patientId, lastName] = line.trim().split(',');
            return new Patient(parseInt(patientId), lastName);
        });

    const strVisits = `
PATIENT_ID,VISIT_DATE,SCORE
2002,2020-09-10,6.8
1001,2020-09-17,5.5
4004,2020-09-24,8.4
2002,2020-10-08,
1001,,6.6
3003,2020-11-12,
4004,2020-11-05,7.0
1001,2020-11-19,5.3
`;

    const visits: Visit[] = strVisits.trim().split('\n')
        .slice(1)
        .map(line => {
            const [patientId, visitDate, score] = line.trim().split(',');
            return new Visit(
                parseInt(patientId),
                visitDate ? parse(visitDate, 'yyyy-MM-dd', new Date()) : null,
                score ? parseFloat(score) : null
            );
        });

    const visitsByPatient: Map<number, Visit[]> = visits.reduce((map, visit) => {
        const patientVisits = map.get(visit.patientId) || [];
        patientVisits.push(visit);
        map.set(visit.patientId, patientVisits);
        return map;
    }, new Map<number, Visit[]>());

    const results: Result[] = patients.map(patient => {
        const patientVisits = visitsByPatient.get(patient.patientId) || [];
        const maxVisitDate = patientVisits.reduce((max, visit) => 
            (visit.visitDate && (!max || visit.visitDate > max)) ? visit.visitDate : max, 
            null as Date | null
        );
        const scores = patientVisits.filter(visit => visit.score !== null).map(visit => visit.score as number);
        const sumScore = scores.reduce((sum, score) => sum + score, 0);
        const meanScore = scores.length > 0 ? sumScore / scores.length : NaN;

        return new Result(patient.patientId, patient.lastName, maxVisitDate, sumScore, meanScore);
    });

    results.forEach(result => console.log(result.toString()));
}).call(this)
