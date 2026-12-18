// Rosetta Code: Write float arrays to a text file - https://rosettacode.org/wiki/Write_float_arrays_to_a_text_file
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to work in work_d/ (D82), with a tab between the columns and LF line ends as the task shows; removal retries (Windows can briefly hold a deleted file). See ATTRIBUTION.md.
import std.stdio;
import std.file;
import std.conv, std.string;
import core.thread : Thread;
import core.time : msecs;

// Windows can briefly hold a deleted file, so removal retries.
void removeWork() {
    foreach (i; 0 .. 50) {
        try { if (exists("work_d")) rmdirRecurse("work_d"); } catch (Exception e) {}
        if (!exists("work_d")) return;
        Thread.sleep(20.msecs);
    }
}

void main() {
    removeWork();
    mkdirRecurse("work_d");

    auto x = [1.0, 2, 3, 1e11];
    auto y = [1.0, 1.4142135623730951,
              1.7320508075688772, 316227.76601683791];
    int xPrecision = 3,
        yPrecision = 5;

    string tmp;
    foreach (i, fx; x)
        tmp ~= format("%." ~ text(xPrecision) ~ "g\t%." ~
                      text(yPrecision) ~ "g\n", fx, y[i]);

    std.file.write("work_d/sqrt.dat", tmp);

    // check: read the file back and print it
    write(readText("work_d/sqrt.dat"));
    removeWork();
}
