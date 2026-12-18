// Rosetta Code: Truncate a file - https://rosettacode.org/wiki/Truncate_a_file
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The RC truncateFile() copies the first bytes to "<name>.trunc"; main() then deletes the original and renames the
// copy over it (the task allows this), after checking the two error cases that the RC code leaves out.
#include <string>
#include <fstream>
#include <filesystem>
#include <iostream>
#include <iterator>
#include <chrono>
#include <thread>
#include <system_error>

using namespace std;
namespace fs = std::filesystem;

void truncateFile(string filename, int max_size) {
  std::ifstream input( filename, std::ios::binary );
  char buffer;
  string outfile = filename + ".trunc";
  ofstream appendFile(outfile, ios_base::out | ios_base::binary);
  for(int i=0; i<max_size; i++) {
    input.read( &buffer, sizeof(buffer) );
    appendFile.write(&buffer,1);
  }
  appendFile.close();
}

static void truncateChecked(const string &filename, int size) {
  if (!fs::is_regular_file(filename)) {
    cout << "File not found\n";
    return;
  }
  if (size >= (long long)fs::file_size(filename)) {
    cout << "Requested file size isn't less than existing size\n";
    return;
  }
  truncateFile(filename, size);
  fs::remove(filename);
  fs::rename(filename + ".trunc", filename);
  cout << "Truncated test.txt to " << size << " bytes\n";
}

static string slurp(const string &name) {
  ifstream in(name, ios::binary);
  return string(istreambuf_iterator<char>(in), istreambuf_iterator<char>());
}

// retries removal (Windows can briefly hold a deleted file)
static void removeWork() {
  for (int i = 0; i < 50; i++) {
    error_code ec;
    fs::remove_all("work_cpp", ec);
    error_code ec2;
    bool there = fs::exists("work_cpp", ec2);
    if (!ec2 && !there) return;
    this_thread::sleep_for(chrono::milliseconds(20));
  }
  fs::remove_all("work_cpp");
}

int main () {
  removeWork();
  fs::create_directories("work_cpp");
  string path = "work_cpp/test.txt";
  fs::copy_file("rsc/test.txt", path);
  cout << "before: test.txt has " << fs::file_size(path) << " bytes\n";
  truncateChecked(path, 10);
  cout << "after: test.txt has " << fs::file_size(path) << " bytes: " << slurp(path) << "\n";
  truncateChecked(path, 10);
  truncateChecked("work_cpp/missing.txt", 5);
  removeWork();
  return 0;
}
