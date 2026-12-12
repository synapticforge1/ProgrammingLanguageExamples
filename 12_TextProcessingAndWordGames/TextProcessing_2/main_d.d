// Rosetta Code: Text processing/2 - https://rosettacode.org/wiki/Text_processing/2
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated for the folder's data file and output format. See ATTRIBUTION.md.
void main() {
    import std.stdio, std.array, std.string, std.regex, std.conv,
           std.algorithm;

    enum fileName = "rsc/readings.txt";
    auto rxDate = `^\d\d\d\d-\d\d-\d\d$`.regex;

    int[string] repeatedDates;
    string[] order; // dates in first-seen order
    int count, invalid, goodReadings;
    foreach (string line; fileName.File.lines) {
        count++;
        try {
            auto parts = line.split;
            if (parts.length != 49)
                throw new Exception("Wrong column count");
            if (parts[0].matchFirst(rxDate).empty)
                throw new Exception("Date is wrong");
            if (parts[0] !in repeatedDates)
                order ~= parts[0];
            repeatedDates[parts[0]]++;
            bool noProblem = true;
            for (int i = 1; i < 48; i += 2) {
                if (parts[i + 1].to!int < 1)
                    // don't break loop because it's validation too.
                    noProblem = false;
                if (!parts[i].isNumeric)
                    throw new Exception("Reading is wrong: " ~ parts[i]);
            }
            if (noProblem)
                goodReadings++;
        } catch (Exception ex) {
            invalid++;
        }
    }

    writefln("File = %s\n\nDuplicated dates:", fileName);
    foreach (d; order)
        if (repeatedDates[d] > 1)
            writefln("  %s (%d times)", d, repeatedDates[d]);
    writefln("\nTotal number of records   : %d", count);
    writefln("Number of invalid records : %d (%.2f%%)", invalid, cast(double) invalid / count * 100.0);
    writefln("Number which are all good : %d (%.2f%%)", goodReadings, cast(double) goodReadings / count * 100.0);
}
