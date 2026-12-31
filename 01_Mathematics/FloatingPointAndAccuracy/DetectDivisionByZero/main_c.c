// Rosetta Code: Detect division by zero - https://rosettacode.org/wiki/Detect_division_by_zero
// Adapted from the Rosetta Code C solution (GFDL 1.3), updated for a Windows build (a vectored exception handler and setjmp instead of sigaction; Windows raises no SIGFPE) and the shared output. See ATTRIBUTION.md.
#include <setjmp.h>
#include <signal.h>
#include <stdio.h>
#include <string.h>
#ifdef _WIN32
#include <windows.h>
#endif

static jmp_buf fpe_env;

#ifdef _WIN32
/* Windows reports an integer division by zero as an exception, not as SIGFPE. */
static LONG WINAPI fpe_filter(EXCEPTION_POINTERS *info)
{
	if (info->ExceptionRecord->ExceptionCode == EXCEPTION_INT_DIVIDE_BY_ZERO)
		longjmp(fpe_env, 1);
	return EXCEPTION_CONTINUE_SEARCH;
}
#else
/* A SIGFPE handler must not return: it jumps back into div_check. */
static void fpe_handler(int sig)
{
	longjmp(fpe_env, 1);
}
#endif

/* Try x / y, catching an attempt to divide by zero; print the quotient as a float. */
void div_check(volatile int x, volatile int y)
{
	volatile int result;
#ifdef _WIN32
	void *handler = AddVectoredExceptionHandler(1, fpe_filter);
#else
	void (*old)(int) = signal(SIGFPE, fpe_handler);
#endif
	int caught = setjmp(fpe_env);
	if (caught == 0) {
#if !defined(__x86_64__) && !defined(__i386__) && !defined(_WIN32)
		/* Note (ARM, RISC-V): integer division by zero gives a value and never traps, so raise the signal x64 would. */
		if (y == 0) raise(SIGFPE);
#endif
		result = x / y;
	}
#ifdef _WIN32
	RemoveVectoredExceptionHandler(handler);
#else
	signal(SIGFPE, old);
#endif
	if (caught == 0) {
		char buf[64];
		snprintf(buf, sizeof buf, "%.14g", (double)x / (double)y);
		if (!strpbrk(buf, ".e")) strcat(buf, ".0");
		printf("%s\n", buf);
	} else {
		printf("Attempt to divide by zero\n");
	}
}

int main(void)
{
	div_check(0, 40);
	div_check(40, 0);
	return 0;
}
