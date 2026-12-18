// Rosetta Code: Rename a file - https://rosettacode.org/wiki/Rename_a_file
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed (D82): works in a fresh work_cpp/ copy of docs/ (removed at the end) so the folder stays unchanged, and skips the filesystem root (needs administrator rights). Windows can briefly lock a just-written directory, so its rename is retried. Removal of the work folder is retried too (Windows can briefly hold a deleted file).
#include <cstdio>
#include <filesystem>
#include <chrono>
#include <cstdlib>
#include <iostream>
#include <thread>

namespace fs = std::filesystem;

static void remove_work()
{
    for (int attempt = 0; attempt < 50; attempt++) {
        std::error_code ec;
        fs::remove_all("work_cpp", ec);
        if (!fs::exists("work_cpp"))
            return;
        std::this_thread::sleep_for(std::chrono::milliseconds(20));
    }
    std::exit(1);
}

int main()
{
    remove_work();
    fs::create_directories("work_cpp/docs");
    fs::copy_file("docs/input.txt", "work_cpp/docs/input.txt");

    if (std::rename("work_cpp/docs/input.txt", "work_cpp/docs/output.txt") == 0)
        std::cout << "Renamed docs/input.txt to docs/output.txt\n";
    for (int attempt = 0; attempt < 100; attempt++) {
        if (std::rename("work_cpp/docs", "work_cpp/mydocs") == 0) {
            std::cout << "Renamed docs to mydocs\n";
            break;
        }
        std::this_thread::sleep_for(std::chrono::milliseconds(20));
    }
    std::cout << "mydocs/output.txt exists: " << (fs::exists("work_cpp/mydocs/output.txt") ? "true" : "false") << "\n";
    remove_work();
    std::cout << "Filesystem root: skipped (needs administrator rights)\n";
    return 0;
}
