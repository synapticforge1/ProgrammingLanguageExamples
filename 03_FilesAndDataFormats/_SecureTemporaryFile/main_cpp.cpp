// Rosetta Code: Secure temporary file - https://rosettacode.org/wiki/Secure_temporary_file
// Adapted from the Rosetta Code C++ solution (GFDL 1.3), updated for the shared output; the named file (mkstemp, or _mktemp_s and _open with O_EXCL on Windows) is written for this collection. See ATTRIBUTION.md.
#include <cstdio>
#include <cstring>
#include <filesystem>
#include <string>
#include <fcntl.h>
#include <unistd.h>
#ifdef _WIN32
#include <io.h>
#include <windows.h>
#endif

int main() {
    // Creates and opens a temporary file with a unique auto-generated filename.
    // If the program closes the file, the file is automatically deleted.
    // The file is also automatically deleted if the program exits normally.
    std::FILE* temp_file_pointer = std::tmpfile();

    // Using functions which take a file pointer as an argument
    std::fputs("Hello world", temp_file_pointer);
    std::rewind(temp_file_pointer);
    char buffer[12];
    std::fgets(buffer, sizeof buffer, temp_file_pointer);
    std::fclose(temp_file_pointer);

    // A named temporary file, created exclusively
    char filename[600];
    int fd;
#ifdef _WIN32
    GetTempPathA(500, filename);
    std::strcat(filename, "prefixXXXXXX");
    _mktemp_s(filename, std::strlen(filename) + 1);
    fd = _open(filename, _O_CREAT | _O_EXCL | _O_RDWR | _O_BINARY, 0600);
#else
    std::strcpy(filename, "/tmp/prefixXXXXXX");
    fd = mkstemp(filename);
#endif
    if (fd < 0) { std::puts("cannot create a temporary file"); return 1; }
    std::printf("Temporary file created exclusively - Exists: %s\n", std::filesystem::exists(filename) ? "true" : "false");

    const char* text = "Hello, temporary file";
    char buf[64] = {0};
    write(fd, text, std::strlen(text));
    lseek(fd, 0, SEEK_SET);
    read(fd, buf, sizeof buf - 1);
    std::printf("Wrote and read back: %s\n", buf);

    close(fd);
    std::filesystem::remove(filename);
    std::printf("Cleanup Check - Exists: %s\n", std::filesystem::exists(filename) ? "true" : "false");
}
