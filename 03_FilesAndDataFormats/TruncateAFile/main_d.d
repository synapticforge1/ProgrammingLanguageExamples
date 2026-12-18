// Rosetta Code: Truncate a file - https://rosettacode.org/wiki/Truncate_a_file
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import std.file, std.exception;
import std.stdio : writeln;

void truncateFile(in string name, in size_t newSize) {
    if (!exists(name) || !isFile(name))
        throw new Exception("File not found");

    auto size = getSize(name);
    if (size <= newSize)
        throw new Exception(
            "Requested file size isn't less than existing size");

    auto content = cast(ubyte[])read(name, newSize);
    if (content.length != newSize)
        throw new Exception("Reading file failed.");

    write(name, content);
    enforce(getSize(name) == newSize);
}

void attempt(in string name, in size_t newSize) {
    try {
        truncateFile(name, newSize);
        writeln("Truncated test.txt to ", newSize, " bytes");
    } catch (Exception e) {
        writeln(e.msg);
    }
}

// retries removal (Windows can briefly hold a deleted file)
void removeWork() {
    import core.thread : Thread;
    import core.time : msecs;
    foreach (i; 0 .. 50) {
        try { if (exists("work_d")) rmdirRecurse("work_d"); } catch (FileException) {}
        if (!exists("work_d")) return;
        Thread.sleep(20.msecs);
    }
    rmdirRecurse("work_d"); // last try: throws if the folder still cannot go
}

void main() {
    removeWork();
    mkdirRecurse("work_d");
    immutable path = "work_d/test.txt";
    copy("rsc/test.txt", path);
    writeln("before: test.txt has ", getSize(path), " bytes");
    attempt(path, 10);
    writeln("after: test.txt has ", getSize(path), " bytes: ", readText(path));
    attempt(path, 10);
    attempt("work_d/missing.txt", 5);
    removeWork();
}
