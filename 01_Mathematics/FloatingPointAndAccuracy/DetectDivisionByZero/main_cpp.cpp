// Rosetta Code: Detect division by zero - https://rosettacode.org/wiki/Detect_division_by_zero
// Adapted from the Rosetta Code C++ solution (GFDL 1.3), updated to leave the handler by longjmp (a vectored exception handler on Windows, which raises no SIGFPE) and to print the shared output. See ATTRIBUTION.md.
#include <csetjmp>
#include <csignal>
#include <cstdio>
#include <cstring>
#include <iostream>
#include <string>
#ifdef _WIN32
#include <windows.h>
#endif

using namespace std;

static jmp_buf fpe_env;

#ifdef _WIN32
LONG WINAPI fpe_handler(EXCEPTION_POINTERS *info)
{
    if (info->ExceptionRecord->ExceptionCode == EXCEPTION_INT_DIVIDE_BY_ZERO)
        longjmp(fpe_env, 1);
    return EXCEPTION_CONTINUE_SEARCH;
}
#else
void fpe_handler(int signal)
{
    longjmp(fpe_env, 1);
}
#endif

string div_check(volatile int a, volatile int b)
{
    volatile int r;
    // Register floating-point exception handler.
#ifdef _WIN32
    void *handler = AddVectoredExceptionHandler(1, fpe_handler);
#else
    auto old = signal(SIGFPE, fpe_handler);
#endif
    int caught = setjmp(fpe_env);
    if (caught == 0) {
#if !defined(__x86_64__) && !defined(__i386__) && !defined(_WIN32)
        // Note (ARM, RISC-V): integer division by zero gives a value and never traps, so raise the signal x64 would.
        if (b == 0) raise(SIGFPE);
#endif
        r = a / b;
    }
#ifdef _WIN32
    RemoveVectoredExceptionHandler(handler);
#else
    signal(SIGFPE, old);
#endif
    if (caught != 0)
        return "Attempt to divide by zero";
    char buf[64];
    snprintf(buf, sizeof buf, "%.14g", (double)a / (double)b);
    if (!strpbrk(buf, ".e")) strcat(buf, ".0");
    return buf;
}

int main()
{
    cout << div_check(0, 40) << endl;
    cout << div_check(40, 0) << endl;
    return 0;
}
