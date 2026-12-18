// Rosetta Code: CSV data manipulation - https://rosettacode.org/wiki/CSV_data_manipulation
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to add the SUM column (the RC code adds 1 to each value), work in work_d/ on a copy of rsc/data.csv and print the result (D82); removal retries (Windows can briefly hold a deleted file). See ATTRIBUTION.md.
import std.stdio, std.csv, std.file, std.typecons, std.array,
       std.algorithm, std.conv, std.range;
import core.thread : Thread;
import core.time : msecs;

// Windows can briefly hold a deleted file, so removal retries.
void removeWork() {
    foreach (i; 0 .. 50) {
        try { if (exists("work_d")) rmdirRecurse("work_d"); } catch (Exception e) {}
        if (!exists("work_d")) return;
        Thread.sleep(20.msecs);
    }
    rmdirRecurse("work_d");
}

void main() {
    removeWork();
    mkdirRecurse("work_d");
    copy("rsc/data.csv", "work_d/csv_data_in.csv");

    {
        auto rows = "work_d/csv_data_in.csv".File.byLine;
        auto fout = "work_d/csv_data_out.csv".File("w");
        fout.writeln(rows.front, ",SUM");
        fout.writef("%(%(%d,%)\n%)", rows.dropOne
                    .map!(r => r.csvReader!int.front.array)
                    .map!(r => r ~ r.sum));
    }

    foreach (line; "work_d/csv_data_out.csv".File.byLine)
        writeln(line);
    removeWork();
}
