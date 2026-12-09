// Rosetta Code: Compare sorting algorithms' performance - https://rosettacode.org/wiki/Compare_sorting_algorithms'_performance
// Adapted from the Rosetta Code C++ solution (GFDL 1.3), updated so the sorts work in place (the RC lambdas take the vector by value and counting_sort never copies its output back). See ATTRIBUTION.md.
#include <algorithm>
#include <chrono>
#include <cstdint>
#include <functional>
#include <iostream>
#include <numeric>
#include <string>
#include <vector>

int64_t measure_execution_time(const std::function<void(std::vector<int32_t>&)>& sort, std::vector<int32_t>& sequence) {
	const auto start_time = std::chrono::high_resolution_clock::now();
	sort(sequence);
	const auto stop_time = std::chrono::high_resolution_clock::now();
	return std::chrono::duration_cast<std::chrono::microseconds>(stop_time - start_time).count();
}

std::vector<int32_t> ones(const int32_t& n) {
	std::vector<int32_t> result(n, 1);
	return result;
}

std::vector<int32_t> ascending(const int32_t& n) {
	std::vector<int32_t> result(n);
	std::iota(result.begin(), result.end(), 1);
	return result;
}

// Fixed-seed LCG instead of std::mt19937 so every language produces the same sequence
std::vector<int32_t> random(const int32_t& n) {
	std::vector<int32_t> result(n);
	uint32_t state = 12345;
	for ( int32_t i = 0; i < n; ++i ) {
		state = ( state * 1103515245u + 12345u ) & 0x7fffffffu;
		result[i] = 1 + (int32_t)( ( state >> 8 ) % (uint32_t)( 10 * n ) );
	}
	return result;
}

std::function<void(std::vector<int32_t>&)> bubble_sort = [](std::vector<int32_t>& vec) {
	int32_t n = vec.size();
	while ( n != 0 ) {
		int32_t n2 = 0;
		for ( int32_t i = 1; i < n; ++i ) {
			if ( vec[i - 1] > vec[i] ) {
				const int32_t temp = vec[i];
				vec[i] = vec[i - 1];
				vec[i - 1] = temp;
				n2 = i;
			}
		}
		n = n2;
	}
};

std::function<void(std::vector<int32_t>&)> insertion_sort = [](std::vector<int32_t>& vec) {
	for ( uint32_t index = 1; index < vec.size(); ++index ) {
		const int32_t value = vec[index];
		int32_t subIndex = index - 1;
		while ( subIndex >= 0 && vec[subIndex] > value ) {
			vec[subIndex + 1] = vec[subIndex];
			subIndex -= 1;
		}
		vec[subIndex + 1] = value;
	}
};

void quick_sort_recursive(std::vector<int32_t>& vec, const int32_t& first, const int32_t& last) {
	if ( last - first < 1 ) {
		return;
	}
	const int32_t pivot = vec[first + ( last - first ) / 2];
	int32_t left = first;
	int32_t right = last;
	while ( left <= right ) {
		while ( vec[left] < pivot ) {
			left += 1;
		}
		while ( vec[right] > pivot ) {
			right -= 1;
		}
		if ( left <= right ) {
			const int32_t temp = vec[left];
			vec[left] = vec[right];
			vec[right] = temp;
			left += 1;
			right -= 1;
		}
	}
	if ( first < right ) {
		quick_sort_recursive(vec, first, right);
	}
	if ( left < last ) {
		quick_sort_recursive(vec, left, last);
	}
}

std::function<void(std::vector<int32_t>&)> quick_sort = [](std::vector<int32_t>& vec) {
	quick_sort_recursive(vec, 0, (int32_t)vec.size() - 1);
};

void counting_sort(std::vector<int32_t>& vec, const int32_t& exponent) {
	const int32_t vec_size = vec.size();
	std::vector<int32_t> output(vec_size, 0);
	std::vector<int32_t> count(10, 0);
	for ( int32_t i = 0; i < vec_size; ++i ) {
		const int32_t t = ( vec[i] / exponent ) % 10;
		count[t] += 1;
	}
	for ( int32_t i = 1; i <= 9; ++i ) {
		count[i] += count[i - 1];
	}
	for ( int32_t i = vec_size - 1; i >= 0; --i ) {
		const int32_t t = ( vec[i] / exponent ) % 10;
		output[count[t] - 1] = vec[i];
		count[t] -= 1;
	}
	vec = output; // the RC code omits this copy back
}

std::function<void(std::vector<int32_t>&)> radix_sort = [](std::vector<int32_t>& vec) {
	const int32_t min = *min_element(vec.begin(), vec.end());
	if ( min < 0 ) { // If there are any negative numbers, make all the numbers positive
		std::for_each(vec.begin(), vec.end(), [min](int32_t& n) { n -= min; });
	}
	const int32_t max = *std::max_element(vec.begin(), vec.end());
	int32_t exponent = 1;
	while ( max / exponent > 0 ) {
		counting_sort(vec, exponent);
		exponent *= 10;
	}
	if ( min < 0 ) { // If there were any negative numbers, return the array to its original values
		std::for_each(vec.begin(), vec.end(), [min](int32_t& n) { n += min; });
	}
};

std::function<void(std::vector<int32_t>&)> shell_sort = [](std::vector<int32_t>& vec) {
	for ( int32_t gap : { 701, 301, 132, 57, 23, 10, 4, 1 } ) { // Marcin Ciura's gap sequence
		for ( uint32_t i = gap; i < vec.size(); ++i ) {
			const int32_t temp = vec[i];
			int32_t j = i;
			while ( j >= gap && vec[j - gap] > temp ) {
				vec[j] = vec[j - gap];
				j -= gap;
			}
			vec[j] = temp;
		}
	}
};

int main() {
	std::vector<int32_t> lengths = { 1, 10, 100, 300 };
	std::vector<std::function<void(std::vector<int32_t>&)>> sorts =
		{ bubble_sort, insertion_sort, quick_sort, radix_sort, shell_sort };
	std::vector<std::string> sort_titles = { "Bubble", "Insert", "Quick", "Radix", "Shell" };
	std::vector<std::string> sequence_titles = { "All Ones", "Ascending", "Random" };

	for ( const int32_t n : lengths ) {
		std::vector<std::vector<int32_t>> sequences = { ones(n), ascending(n), random(n) };
		for ( uint32_t i = 0; i < sequences.size(); ++i ) {
			for ( uint32_t j = 0; j < sorts.size(); ++j ) {
				std::vector<int32_t> work = sequences[i];
				const int64_t micros = measure_execution_time(sorts[j], work);
				bool ok = std::is_sorted(work.begin(), work.end());
				int64_t sum = std::accumulate(work.begin(), work.end(), (int64_t)0);
				std::cout << sequence_titles[i] << " " << sort_titles[j] << " n=" << n
				          << " sorted=" << ( ok ? "true" : "false" ) << " sum=" << sum << "\n";
				std::cerr << "time " << sequence_titles[i] << " " << sort_titles[j] << " n=" << n << ": " << micros << " us\n";
			}
		}
	}
}
