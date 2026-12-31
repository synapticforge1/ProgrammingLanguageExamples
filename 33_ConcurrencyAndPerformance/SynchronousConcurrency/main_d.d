// Rosetta Code: Synchronous concurrency - https://rosettacode.org/wiki/Synchronous_concurrency
// Based on the Rosetta Code D solution (GFDL 1.3), adapted to the shared test data (the final line is "Printed N lines."). See ATTRIBUTION.md.
import std.algorithm, std.concurrency, std.stdio;

void main() {
    auto printer = spawn(&printTask, thisTid);
    auto f = File("rsc/input.txt","r");
    foreach (string line; lines(f))
        send(printer, line);
    send(printer, true);    //EOF
    auto n = receiveOnly!(int)();
    stdout.writefln("Printed %d lines.", n);
}

void printTask(Tid reader) {
    int n = 0;
    for (bool eof = false; !eof;) 
        receive(
            (string line) {stdout.write(line); n++;},
            (bool) {send(reader, n); eof = true;}
        );
}
