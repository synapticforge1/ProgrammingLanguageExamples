// @ts-ignore
import { parse } from 'npm:date-fns';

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
        return `Patient ID: ${this.patientId}, Last Name: ${this.lastName}, Max Visit Date: ${this.maxVisitDate?.toISOString().split('T')[0] || 'N/A'}, Sum Score: ${this.sumScore.toFixed(1)}, Mean Score: ${this.meanScore.toFixed(1)}`;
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