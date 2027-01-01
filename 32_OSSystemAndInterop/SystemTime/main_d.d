// Rosetta Code: System time - https://rosettacode.org/wiki/System_time
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared output (D43). See ATTRIBUTION.md.
// D43: the time goes to stderr; stdout gets one check line computed from the year read (verify ignores stderr).
// Changed (D102): every language prints the time as YYYY-MM-DD HH:MM:SS UTC.
import std.stdio;
import std.datetime : Clock, UTC;

void main() {
    auto now = Clock.currTime(UTC());
    stderr.writefln("%04d-%02d-%02d %02d:%02d:%02d UTC", now.year, cast(int) now.month, now.day, now.hour, now.minute, now.second);
    writeln("System time read: year >= 2025: ", now.year >= 2025 ? "true" : "false");
}
