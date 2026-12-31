// Rosetta Code: Merge and aggregate datasets - https://rosettacode.org/wiki/Merge_and_aggregate_datasets
// Transliterated from main_py.py (Rosetta Code has no Kotlin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import java.time.LocalDate
import java.util.Locale

data class Patient(val patientId: Int, val lastName: String)

data class Visit(val patientId: Int, val visitDate: LocalDate?, val score: Double?)

// Note (JVM): numbers follow the system's language (17,4 in German), so Locale.ROOT is named; NaN would print as "NaN".
fun oneDecimal(x: Double): String = if (x.isNaN()) "nan" else String.format(Locale.ROOT, "%.1f", x)

data class Result(
    val patientId: Int,
    val lastName: String,
    val maxVisitDate: LocalDate?,
    val sumScore: Double,
    val meanScore: Double
) {
    override fun toString() =
        "Patient ID: $patientId, Last Name: $lastName, Max Visit Date: ${maxVisitDate ?: "None"}, " +
            "Sum Score: ${oneDecimal(sumScore)}, Mean Score: ${oneDecimal(meanScore)}"
}

val strPatients = """
    PATIENT_ID,LASTNAME
    1001,Hopper
    4004,Wirth
    3003,Kemeny
    2002,Gosling
    5005,Kurtz
"""

val strVisits = """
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

fun rows(text: String): List<List<String>> = text.trim().lines().drop(1).map { it.trim().split(",") }

fun main() {
    val patients = rows(strPatients).map { Patient(it[0].toInt(), it[1]) }
    val visits = rows(strVisits).map { (id, date, score) ->
        Visit(id.toInt(), if (date.isEmpty()) null else LocalDate.parse(date), score.toDoubleOrNull())
    }

    val visitsByPatient = visits.groupBy { it.patientId }

    val results = patients.map { patient ->
        val patientVisits = visitsByPatient[patient.patientId].orEmpty()
        val maxVisitDate = patientVisits.mapNotNull { it.visitDate }.maxOrNull()
        val scores = patientVisits.mapNotNull { it.score }
        // average() of an empty list is NaN
        Result(patient.patientId, patient.lastName, maxVisitDate, scores.sum(), scores.average())
    }

    results.forEach(::println)
}
