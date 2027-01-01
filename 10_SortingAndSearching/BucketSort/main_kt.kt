// Original example from this collection (not a Rosetta Code task): Bucket sort
// Transliterated from main_py.py.
import java.util.Locale

fun insertionSort(bucket: MutableList<Double>) {
    for (i in 1 until bucket.size) {
        val value = bucket[i]
        var j = i - 1
        while (j >= 0 && value < bucket[j]) {
            bucket[j + 1] = bucket[j]
            j--
        }
        bucket[j + 1] = value
    }
}

fun bucketSort(input: List<Double>): List<Double> {
    // Find the maximum value; it and the length of the list decide which value goes into which bucket
    val n = input.size
    val size = input.max() / n

    // Create n empty buckets
    val buckets = List(n) { mutableListOf<Double>() }

    // Put the values into the buckets based on the size
    for (x in input) {
        val j = (x / size).toInt()
        buckets[if (j != n) j else n - 1].add(x)
    }

    // Sort the values within each bucket
    buckets.forEach(::insertionSort)

    // Join the sorted buckets into a single list
    return buckets.flatten()
}

fun text(numbers: List<Double>) = numbers.joinToString(", ", "[", "]") { "%.2f".format(Locale.ROOT, it) }

fun main() {
    // The numbers must be 0 or more, with at least one above 0
    for (input in listOf(
        listOf(1.20, 0.22, 0.43, 0.36, 0.39, 0.27),
        listOf(29.0, 3.0, 11.5, 7.0, 3.0, 50.0, 18.25, 25.0, 0.0, 7.0),
    )) {
        println("ORIGINAL LIST:")
        println(text(input))
        println("SORTED LIST:")
        println(text(bucketSort(input)))
    }
}
