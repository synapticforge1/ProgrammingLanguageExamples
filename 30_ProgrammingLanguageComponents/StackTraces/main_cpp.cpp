// Rosetta Code: Stack traces - https://rosettacode.org/wiki/Stack_traces
// Transliterated from main_c.c (Rosetta Code has no C++ solution). C++23's std::stacktrace is not in libc++, so by D73 each function holds a Frame object (RAII) that records std::source_location on a stack, which inner prints. See ATTRIBUTION.md.
#include <cstdio>
#include <source_location>
#include <string>
#include <vector>

static std::vector<std::source_location> stack;

struct Frame {
    Frame(std::source_location l = std::source_location::current()) { stack.push_back(l); }
    ~Frame() { stack.pop_back(); }
};

static std::string base_name(const char *path) {
    std::string s = path;
    return s.substr(s.find_last_of("/\\") + 1);
}

void print_stack_trace() {
    for (auto it = stack.rbegin(); it != stack.rend(); ++it)
        std::printf("%s at %s:%u\n", it->function_name(), base_name(it->file_name()).c_str(), (unsigned)it->line());
}

void inner() { Frame f; print_stack_trace(); }
void middle() { Frame f; inner(); }
void outer() { Frame f; middle(); }

int main() {
    Frame f;
    outer();
}
