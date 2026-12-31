// Rosetta Code: Merge and aggregate datasets - https://rosettacode.org/wiki/Merge_and_aggregate_datasets
// Based on the Rosetta Code Java solution (GFDL 1.3), adapted to the shared test data and output (patients in input order). See ATTRIBUTION.md.
import java.util.Arrays;
import java.util.Comparator;
import java.util.DoubleSummaryStatistics;
import java.util.List;
import java.util.Locale;

public final class Main {

	public static void main(String[] args) {
		List<Patient> patients = Arrays.asList(
			new Patient("1001", "Hopper"),
			new Patient("4004", "Wirth"),
			new Patient("3003", "Kemeny"),
			new Patient("2002", "Gosling"),
			new Patient("5005", "Kurtz") );

		List<Visit> visits = Arrays.asList(
			new Visit("2002", "2020-09-10", 6.8),
			new Visit("1001", "2020-09-17", 5.5),
			new Visit("4004", "2020-09-24", 8.4),
			new Visit("2002", "2020-10-08", null),
			new Visit("1001", ""          , 6.6),
			new Visit("3003", "2020-11-12", null),
			new Visit("4004", "2020-11-05", 7.0),
			new Visit("1001", "2020-11-19", 5.3) );

		for ( Patient patient : patients ) {
			List<Visit> patientVisits = visits.stream().filter( v -> v.visitID.equals(patient.patientID) ).toList();
			String lastVisit = patientVisits.stream()
				.map( v -> v.visitDate ).filter( d -> ! d.isEmpty() ).max(Comparator.naturalOrder()).orElse("None");
			DoubleSummaryStatistics statistics = patientVisits.stream()
				.filter( v -> v.score != null ).mapToDouble(Visit::score).summaryStatistics();
			// Note (Java): numbers follow the system's language (17,4 in German), so Locale.ROOT is named.
			String scoreSum = String.format(Locale.ROOT, "%.1f", statistics.getSum());
			// Note (Java): getAverage() of no values is 0.0, not NaN, so the count is tested.
			String scoreAverage = ( statistics.getCount() == 0 )
				? "nan" : String.format(Locale.ROOT, "%.1f", statistics.getAverage());
			String patientDetails = String.format("Patient ID: %s, Last Name: %s, Max Visit Date: %s, Sum Score: %s, Mean Score: %s",
				patient.patientID, patient.lastName, lastVisit, scoreSum, scoreAverage);
			System.out.println(patientDetails);
		}
	}

	private static record Patient(String patientID, String lastName) {}
	private static record Visit(String visitID, String visitDate, Double score) {}

}
