// Rosetta Code: User input/Text - https://rosettacode.org/wiki/User_input/Text
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.stdio;
import std.string;

void main() {
    long number;
    write("Enter a Number: ");
    stdout.flush();
    readf("%d", &number);

    char[] str;
    write("Enter a String: ");
    stdout.flush();
    readf(" %s\n", &str);

    write("\n--- Results ---\nYour input:\n ", number, " ", str, "\n");
}
