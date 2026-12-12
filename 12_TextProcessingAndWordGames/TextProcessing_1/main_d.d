// Rosetta Code: Text processing/1 - https://rosettacode.org/wiki/Text_processing/1
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated for the shared test data and output format (and C strtod, since to!double is not always correctly rounded). See ATTRIBUTION.md.

void main() {
    import std.stdio, std.conv, std.string;
    import core.stdc.stdlib : strtod;

    enum fileName = "rsc/readings.txt";
    enum readings = 24; // per line

    int noData, noDataMax = -1;
    string noDataMaxLine;
    string lastDate;

    double fileTotal = 0.0;
    int fileValues;

    foreach (char[] line; fileName.File.byLine) {
        double lineTotal = 0.0;
        int lineValues;

        // Extract field info.
        const parts = line.split;
        if (parts.length == 0)
            continue;
        const date = parts[0];
        lastDate = date.idup;
        const fields = parts[1 .. $];
        if (parts.length != readings * 2 + 1) {
            writefln("Line:  %s does not have 49 fields and has been ignored", date);
            continue;
        }

        for (int i; i < fields.length; i += 2) {
            immutable value = strtod(fields[i].toStringz, null);
            immutable flag = fields[i + 1].to!int;

            if (flag < 1) {
                noData++;
                continue;
            }

            // Check run of data-absent fields.
            if (noDataMax < noData && noData > 0) {
                noDataMax = noData;
                noDataMaxLine = date.idup;
            }

            // Re-initialise run of noData counter.
            noData = 0;

            // Gather values for averaging.
            lineTotal += value;
            lineValues++;
        }

        // Totals for the file so far.
        fileTotal += lineTotal;
        fileValues += lineValues;

        writefln("Line:  %s  Reject: %2d  Accept: %2d  Line_tot: %7.3f  Line_avg: %7.3f",
                 date,
                 readings - lineValues,
                 lineValues,
                 lineTotal,
                 (lineValues > 0) ? lineTotal / lineValues : 0.0);
    }

    if (noData > noDataMax) {
        noDataMax = noData;
        noDataMaxLine = lastDate;
    }

    writeln("\nFile     = readings.txt");
    writefln("Total    = %7.3f", fileTotal);
    writefln("Readings = %d", fileValues);
    writefln("Average  = %-7.3f", fileValues > 0 ? fileTotal / fileValues : 0.0);

    writefln("\nMaximum run of %d consecutive false readings", noDataMax);
    writefln("ends at line starting with date: %s", noDataMaxLine);
}
