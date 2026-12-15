// Rosetta Code: String matching - https://rosettacode.org/wiki/String_matching
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream>
#include <string>
using namespace std;

static const char* tf(bool b) { return b ? "True" : "False"; }

int main() {
    string s1 = "abracadabra";
    string s2 = "abra";
    // Beginning
    bool begins = s1.compare(0, s2.size(), s2) == 0;
    // End
    bool ends = s1.size() >= s2.size() && s1.compare(s1.size() - s2.size(), s2.size(), s2) == 0;
    cout << s1 << " begins with " << s2 << ": " << tf(begins) << "\n";
    cout << s1 << " ends with " << s2 << ": " << tf(ends) << "\n";
    // Anywhere
    size_t loc = s1.find(s2);
    if (loc != string::npos) {
        cout << s1 << " contains " << s2 << " at these indices: ";
        bool first = true;
        while (loc != string::npos) {
            if (!first) cout << ", ";
            cout << loc;
            first = false;
            loc = s1.find(s2, loc + 1);
        }
        cout << "\n";
    } else {
        cout << s1 << " does not contain " << s2 << ".\n";
    }
}
