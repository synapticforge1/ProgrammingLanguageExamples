// Rosetta Code: Use another language to call a function - https://rosettacode.org/wiki/Use_another_language_to_call_a_function
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated to run as the Query process. See ATTRIBUTION.md.
// D37: host.c (the task's C main) calls Query by starting this program: it reads the buffer capacity as a decimal line on stdin and prints the string and a newline if it fits, nothing if not.
import core.stdc.string;
import std.stdio;
import std.string : strip;
import std.conv : to;

extern(C) bool query(char *data, size_t *length) pure nothrow {
    immutable text = "Here am I";

    if (*length < text.length) {
        *length = 0; // Also clears length.
        return false;
    } else {
        memcpy(data, text.ptr, text.length);
        *length = text.length;
        return true;
    }
}

void main() {
    auto line = readln().strip();
    if (line.length == 0) return;
    char[1024] buffer;
    size_t size = line.to!size_t;
    if (size > buffer.length) size = buffer.length;
    if (query(buffer.ptr, &size))
        writeln(buffer[0 .. size]);
}
