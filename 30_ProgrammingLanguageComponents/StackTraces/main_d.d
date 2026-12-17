// Rosetta Code: Stack traces - https://rosettacode.org/wiki/Stack_traces
// Adapted from the Rosetta Code D solution (GFDL 1.3), updated for this build: ldc2 -O has no debug info, so defaultTraceHandler prints only addresses (no names, and addresses vary). Each function therefore records its own name (__FUNCTION__, __FILE__) on a stack that inner prints (D73). See ATTRIBUTION.md.
import std.stdio, std.path;

string[] stack;

void inner() {
    stack ~= __FUNCTION__;
    foreach_reverse (s; stack) writeln("in void ", s, "()");
    writeln("(file ", baseName(__FILE__), ")");
    stack.length -= 1;
}
void middle() { stack ~= __FUNCTION__; inner; stack.length -= 1; }
void outer() { stack ~= __FUNCTION__; middle; stack.length -= 1; }

void main() {
    stack ~= __FUNCTION__;
    outer;
    stack.length -= 1;
    "After the stack trace.".writeln;
}
