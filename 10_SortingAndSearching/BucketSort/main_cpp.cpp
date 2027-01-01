// Original example from this collection (not a Rosetta Code task): Bucket sort
// Transliterated from main_py.py.
#include <algorithm>
#include <print>
#include <vector>

using Numbers = std::vector<double>;

void insertion_sort(Numbers& bucket) {
    for (int i = 1; i < std::ssize(bucket); i++) {
        double var = bucket[i];
        int j = i - 1;
        while (j >= 0 && var < bucket[j]) {
            bucket[j + 1] = bucket[j];
            j--;
        }
        bucket[j + 1] = var;
    }
}

Numbers bucket_sort(const Numbers& input) {
    // Find the maximum value; it and the length of the list decide which value goes into which bucket
    const std::size_t n = input.size();
    const double size = std::ranges::max(input) / n;

    // Create n empty buckets
    std::vector<Numbers> buckets(n);

    // Put the values into the buckets based on the size
    for (double x : input) {
        const auto j = static_cast<std::size_t>(x / size);
        buckets[j != n ? j : n - 1].push_back(x);
    }

    // Sort the values within each bucket
    for (auto& bucket : buckets) insertion_sort(bucket);

    // Join the sorted buckets into a single list
    Numbers output;
    for (const auto& bucket : buckets) output.insert(output.end(), bucket.begin(), bucket.end());
    return output;
}

int main() {
    // The numbers must be 0 or more, with at least one above 0
    for (const Numbers& input : {Numbers{1.20, 0.22, 0.43, 0.36, 0.39, 0.27},
                                 Numbers{29, 3, 11.5, 7, 3, 50, 18.25, 25, 0, 7}}) {
        std::println("ORIGINAL LIST:");
        std::println("{::.2f}", input);
        std::println("SORTED LIST:");
        std::println("{::.2f}", bucket_sort(input));
    }
}
