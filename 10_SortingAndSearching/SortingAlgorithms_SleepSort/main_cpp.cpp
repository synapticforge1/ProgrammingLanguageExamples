// Rosetta Code: Sorting algorithms/Sleep sort - https://rosettacode.org/wiki/Sorting_algorithms/Sleep_sort
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <chrono>
#include <iostream>
#include <mutex>
#include <thread>
#include <vector>

int main() {
  std::vector<int> values = {3, 1, 4, 1, 5, 9, 2, 6};
  std::vector<std::thread> threads;
  std::mutex out_lock;

  for (size_t i = 0; i < values.size(); ++i) std::cout << (i ? " " : "") << values[i];
  std::cout << std::endl;

  for (size_t i = 0; i < values.size(); ++i) {
    threads.emplace_back([i, &values, &out_lock]() {
      int arg = values[i];
      std::this_thread::sleep_for(std::chrono::milliseconds(arg * 50));
      std::lock_guard<std::mutex> guard(out_lock);
      std::cout << arg << ' ' << std::flush;
    });
  }

  for (auto& thread : threads) {
    thread.join();
  }
  std::cout << std::endl;
}
