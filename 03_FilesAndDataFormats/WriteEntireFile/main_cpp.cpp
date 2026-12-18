// Rosetta Code: Write entire file - https://rosettacode.org/wiki/Write_entire_file
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed (D82): works in a fresh work_cpp/ folder and removes it at the end, so the example folder stays unchanged. Retries removal (Windows can briefly hold a deleted file).
#include <filesystem>
#include <fstream>
#include <iostream>
#include <iterator>
#include <string>
#include <chrono>
#include <thread>
using namespace std;

namespace fs = std::filesystem;

// Remove the work folder, retrying while it still exists (Windows can briefly hold a deleted file).
void removeWork()
{
    for (int i = 0; i < 50 && fs::exists("work_cpp"); i++) {
        std::error_code ec;
        fs::remove_all("work_cpp", ec);
        if (!fs::exists("work_cpp")) break;
        this_thread::sleep_for(chrono::milliseconds(20));
    }
}

int main()
{
    string oldText = "Old content, longer than the new text.";
    string newText = "Sample text.";
    removeWork();
    fs::create_directories("work_cpp");

    ofstream file("work_cpp/filename.txt");
    file << oldText;
    file.close();
    cout << "wrote filename.txt (" << fs::file_size("work_cpp/filename.txt") << " bytes)\n";

    ofstream file2("work_cpp/filename.txt");
    file2 << newText;
    file2.close();
    cout << "overwrote filename.txt (" << fs::file_size("work_cpp/filename.txt") << " bytes)\n";

    ifstream in("work_cpp/filename.txt");
    string back((istreambuf_iterator<char>(in)), istreambuf_iterator<char>());
    in.close();
    cout << "read back: " << back << "\n";

    removeWork();
    return 0;
}
