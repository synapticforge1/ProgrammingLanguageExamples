// Rosetta Code: Remove lines from a file - https://rosettacode.org/wiki/Remove_lines_from_a_file
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// deleteLines is the RC code (`body` became `do`, which current D requires); main copies rsc/input_original.txt into a fresh work_d/ folder (D82), prints, deletes 3 lines from line 2, prints again and cleans up (retries removal: Windows can briefly hold a deleted file); printFile is new.
import std.stdio, std.file, std.string, std.path, core.thread, core.time;

// Windows can briefly hold a deleted file: retry the removal up to 50 times, 20 ms apart.
void removeWork() {
    foreach (i; 0 .. 50) {
        try { if (exists("work_d")) rmdirRecurse("work_d"); } catch (FileException e) { }
        if (!exists("work_d")) return;
        Thread.sleep(msecs(20));
    }
    throw new Exception("cannot remove work_d");
}

void main() {
    removeWork();
    mkdirRecurse("work_d");
    copy("rsc/input_original.txt", "work_d/input.txt");
    printFile("work_d/input.txt", "before removal");
    deleteLines("work_d/input.txt", 2, 3);
    printFile("work_d/input.txt", "after removal of 3 lines starting from the second");
    removeWork();
}

void printFile(string name, string message) {
    writeln("\nContents of ", baseName(name), " ", message, ":");
    foreach (line; readText(name).splitLines())
        writeln(line.strip());
}

void deleteLines(string name, int start, int num)
in {
    assert(start > 0, "Line counting must start at 1");
} do {
    start--;

    if (!exists(name) || !isFile(name))
        throw new FileException("File not found");

    auto lines = readText(name).splitLines();
    if (lines.length < start + num)
        throw new Exception("Can't delete lines past the end of file!");

    auto f = File(name, "w");
    foreach (int i, line; lines) {
        if (start > i || i >= start + num)
            f.writeln(line);
    }
}
