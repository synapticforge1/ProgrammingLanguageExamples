// Rosetta Code: Text processing/1 - https://rosettacode.org/wiki/Text_processing/1
// Adapted from the Rosetta Code C++ solution (GFDL 1.3), updated for the standard library only (no Boost) and the shared output format. See ATTRIBUTION.md.
#include <cstdio>
#include <cstdlib>
#include <fstream>
#include <iostream>
#include <sstream>
#include <string>
#include <vector>

using std::cout;
using std::endl;
const int NumFlags = 24;

int main()
{
    std::ifstream file("rsc/readings.txt");

    int badCount = 0;
    std::string badDate;
    int badCountMax = -1;
    double grandTotal = 0.0;
    int readings = 0;
    std::string date;
    char buf[160];

    std::string line;
    while(std::getline(file, line))
    {
        std::vector<std::string> tokens;
        std::istringstream in(line);
        std::string tok;
        while(in >> tok) tokens.push_back(tok);
        if(tokens.empty()) continue;
        date = tokens[0];

        if(tokens.size() != NumFlags * 2 + 1)
        {
            cout << "Line:  " << date << " does not have 49 fields and has been ignored" << endl;
            continue;
        }

        double total = 0.0;
        int accepted = 0;
        for(size_t i = 1; i < tokens.size(); i += 2)
        {
            double val = std::strtod(tokens[i].c_str(), nullptr);
            int flag = std::atoi(tokens[i+1].c_str());
            if(flag > 0)
            {
                total += val;
                ++accepted;
                if(badCount > badCountMax)
                {
                    badCountMax = badCount;
                    badDate = date;
                }
                badCount = 0;
            }
            else
            {
                ++badCount;
            }
        }
        grandTotal += total;
        readings += accepted;

        std::snprintf(buf, sizeof buf, "Line:  %s  Reject: %2d  Accept: %2d  Line_tot: %7.3f  Line_avg: %7.3f",
                      date.c_str(), NumFlags - accepted, accepted, total, accepted > 0 ? total / accepted : 0.0);
        cout << buf << endl;
    }
    if(badCount > badCountMax)
    {
        badCountMax = badCount;
        badDate = date;
    }
    std::snprintf(buf, sizeof buf, "\nFile     = readings.txt\nTotal    = %7.3f\nReadings = %d\nAverage  = %-7.3f",
                  grandTotal, readings, readings > 0 ? grandTotal / readings : 0.0);
    cout << buf << endl;
    cout << "\nMaximum run of " << badCountMax << " consecutive false readings" << endl;
    cout << "ends at line starting with date: " << badDate << endl;
}
