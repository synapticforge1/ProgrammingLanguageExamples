// Rosetta Code: Use another language to call a function - https://rosettacode.org/wiki/Use_another_language_to_call_a_function
// The task's C main (GFDL 1.3), with a Query that runs the other language's program. See ATTRIBUTION.md.
// D37: the owner chose one method for all 25 languages: this host starts the language's program (argv[1..]) as a
// child process. Protocol: Query writes the buffer capacity (*Length) to the child's stdin as a decimal line; the
// child (the real Query) prints "Here am I" and a newline if it fits in that capacity, and prints nothing if not.
// Query copies a non-empty reply into Data, sets *Length to its length and returns 1; an empty reply returns 0.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <windows.h>

static int g_argc;
static char **g_argv;

// Append one argument to the command line, quoted by the CommandLineToArgvW rules.
static void add_arg(char *cmd, const char *a) {
    if (*cmd) strcat(cmd, " ");
    if (*a && !strpbrk(a, " \t\n\v\"")) { strcat(cmd, a); return; }
    char *p = cmd + strlen(cmd);
    *p++ = '"';
    for (const char *s = a;; s++) {
        int bs = 0;
        while (*s == '\\') { s++; bs++; }
        if (*s == 0) { while (bs--) { *p++ = '\\'; *p++ = '\\'; } break; }
        if (*s == '"') { while (bs--) { *p++ = '\\'; *p++ = '\\'; } *p++ = '\\'; *p++ = '"'; }
        else { while (bs--) *p++ = '\\'; *p++ = *s; }
    }
    *p++ = '"';
    *p = 0;
}

// The Query of the task, implemented by the program in g_argv[1..].
int Query(char *Data, size_t *Length) {
    SECURITY_ATTRIBUTES sa = { sizeof sa, NULL, TRUE };
    HANDLE inR, inW, outR, outW;
    if (!CreatePipe(&inR, &inW, &sa, 0) || !CreatePipe(&outR, &outW, &sa, 0)) return 0;
    SetHandleInformation(inW, HANDLE_FLAG_INHERIT, 0);
    SetHandleInformation(outR, HANDLE_FLAG_INHERIT, 0);

    char *cmd = calloc(1, 32768);
    for (int i = 1; i < g_argc; i++) add_arg(cmd, g_argv[i]);

    STARTUPINFOA si = { sizeof si };
    si.dwFlags = STARTF_USESTDHANDLES;
    si.hStdInput = inR;
    si.hStdOutput = outW;
    si.hStdError = GetStdHandle(STD_ERROR_HANDLE);
    PROCESS_INFORMATION pi;
    if (!CreateProcessA(NULL, cmd, NULL, NULL, TRUE, 0, NULL, NULL, &si, &pi)) {
        // A .bat or .cmd shim (such as dart) is not found as an exe: run it through cmd.exe.
        char *via = calloc(1, 32768);
        snprintf(via, 32768, "cmd.exe /c \"%s\"", cmd);
        BOOL ok = CreateProcessA(NULL, via, NULL, NULL, TRUE, 0, NULL, NULL, &si, &pi);
        free(via);
        if (!ok) {
            fprintf(stderr, "cannot start: %s\n", cmd);
            return 0;
        }
    }
    CloseHandle(inR);
    CloseHandle(outW);

    char line[32];
    int n = snprintf(line, sizeof line, "%zu\n", *Length);
    DWORD got;
    WriteFile(inW, line, n, &got, NULL);
    CloseHandle(inW);

    char reply[4096];
    size_t len = 0;
    while (len < sizeof reply - 1 && ReadFile(outR, reply + len, (DWORD)(sizeof reply - 1 - len), &got, NULL) && got > 0)
        len += got;
    CloseHandle(outR);
    WaitForSingleObject(pi.hProcess, INFINITE);
    CloseHandle(pi.hProcess);
    CloseHandle(pi.hThread);
    free(cmd);

    while (len > 0 && (reply[len - 1] == '\n' || reply[len - 1] == '\r')) len--;
    if (len == 0 || len > *Length) return 0;
    memcpy(Data, reply, len);
    *Length = len;
    return 1;
}

int main(int argc, char *argv[]) {
    g_argc = argc;
    g_argv = argv;
    char Buffer[1024];
    size_t Size = sizeof(Buffer);

    if (0 == Query(Buffer, &Size)) {
        printf("failed to call Query\n");
    } else {
        char *Ptr = Buffer;
        while (Size-- > 0) putchar(*Ptr++);
        putchar('\n');
    }

    // The failing case: a 4-byte buffer has no room for "Here am I", so Query returns 0.
    Size = 4;
    if (0 == Query(Buffer, &Size)) {
        printf("failed to call Query\n");
    } else {
        char *Ptr = Buffer;
        while (Size-- > 0) putchar(*Ptr++);
        putchar('\n');
    }
    return 0;
}
