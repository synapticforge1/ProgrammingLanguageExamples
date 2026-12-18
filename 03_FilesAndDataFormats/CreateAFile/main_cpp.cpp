// Rosetta Code: Create a file - https://rosettacode.org/wiki/Create_a_file
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to work in work_cpp/ and skip the root (D82); removal retries (Windows can briefly hold a deleted file). See ATTRIBUTION.md.
#include <filesystem>
#include <fstream>
#include <iostream>
#include <chrono>
#include <system_error>
#include <thread>

namespace fs = std::filesystem;

// Windows can briefly hold a deleted file, so removal retries.
static void remove_work() {
    for (int i = 0; i < 50; i++) {
        std::error_code ec;
        fs::remove_all("work_cpp", ec);
        if (!fs::exists("work_cpp")) return;
        std::this_thread::sleep_for(std::chrono::milliseconds(20));
    }
}

int main() {
    remove_work();
    fs::create_directory("work_cpp");

    if (fs::create_directory("work_cpp/docs"))
        std::cout << "docs successfully created\n";
    else
        std::cout << "docs already exists\n";

    std::fstream f("work_cpp/output.txt", std::ios::out);
    f.close();
    std::cout << "output.txt successfully created\n";

    std::cout << "Filesystem root skipped (D82): creating files there needs administrator rights\n";
    remove_work();
}
