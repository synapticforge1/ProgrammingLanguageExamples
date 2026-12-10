// Rosetta Code: Text processing/2 - https://rosettacode.org/wiki/Text_processing/2
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data (std::regex instead of Boost). See ATTRIBUTION.md.
#include <fstream>
#include <iostream>
#include <vector>
#include <string>
#include <map>
#include <cstdlib>
#include <cstdio>
#include <algorithm>
#include <regex>
using namespace std;

regex e("\\s+");

string trim(const string &s) {
   size_t b = s.find_first_not_of(" \t\r\n");
   if (b == string::npos) return "";
   size_t en = s.find_last_not_of(" \t\r\n");
   return s.substr(b, en - b + 1);
}

int main() {
   const char *path = "rsc/readings.txt";
   ifstream infile(path);
   if (!infile.is_open()) {
      cerr << "Can't open file " << path << '\n';
      return 1;
   }
   map<string, int> counts;       // datestamp -> occurrences
   vector<string> order;          // datestamps in first-seen order
   int count = 0, invalid = 0, all_ok = 0;
   string eingabe;
   while (getline(infile, eingabe)) {
      count++;
      string t = trim(eingabe);
      vector<string> fields(sregex_token_iterator(t.begin(), t.end(), e, -1), sregex_token_iterator());
      if (fields.size() == 49) {   // we expect 49 fields in a record
         if (counts[fields[0]]++ == 0) order.push_back(fields[0]);
         int good = 0;
         for (size_t n = 2; n < fields.size(); n += 2)
            if (atoi(fields[n].c_str()) >= 1) good++;
         if (good == 24) all_ok++;
      } else
         invalid++;
   }
   infile.close();
   cout << "File = " << path << "\n\nDuplicated dates:\n";
   for (const string &d : order)
      if (counts[d] > 1) cout << "  " << d << " (" << counts[d] << " times)\n";
   cout << "\nTotal number of records   : " << count << '\n';
   char buf[100];
   snprintf(buf, sizeof buf, "Number of invalid records : %d (%.2f%%)\n", invalid, (double)invalid / count * 100.0);
   cout << buf;
   snprintf(buf, sizeof buf, "Number which are all good : %d (%.2f%%)\n", all_ok, (double)all_ok / count * 100.0);
   cout << buf;
   return 0;
}
