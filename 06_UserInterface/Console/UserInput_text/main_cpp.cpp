// Rosetta Code: User input/Text - https://rosettacode.org/wiki/User_input/Text
// Based on the Rosetta Code C++ solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <iostream>
#include <limits>
#include <string>
using namespace std;

int main()
{
     // while probably all current implementations have int wide enough for 75000, the C++ standard
     // only guarantees this for long int.
     long int integer_input;
     string string_input;
     cout << "Enter a Number: " << flush;
     if (!(cin >> integer_input))
     {
          cout << "Error: Please enter a valid integer for the number." << endl;
          return 0;
     }
     cin.ignore(numeric_limits<streamsize>::max(), '\n');
     cout << "Enter a String: " << flush;
     getline(cin, string_input);
     if (!string_input.empty() && string_input.back() == '\r') string_input.pop_back();
     cout << "\n--- Results ---\nYour input:\n " << integer_input << " " << string_input << "\n";
     return 0;
}
